import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:crypto/crypto.dart' as crypto;
import 'package:pointycastle/pointycastle.dart' as pointy;
import 'package:pointycastle/key_derivators/pbkdf2.dart';
import 'package:pointycastle/macs/hmac.dart';
import 'package:pointycastle/digests/sha256.dart';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/private_vault_item_model.dart';
import '../firebase_config.dart';

class PrivateVaultService {
  final _firestore = FirebaseConfig.firestore;
  final _storage = FirebaseConfig.storage;
  final _secureStorage = const FlutterSecureStorage();

  // Derive AES key from password using PBKDF2
  Future<encrypt.Key> deriveKey(String password, {String? salt}) async {
    final saltBytes = salt != null ? base64Decode(salt) : base64Decode(generateSalt());
    final key = pbkdf2(password, saltBytes, 100000, 32);
    return encrypt.Key(key);
  }

  // Store and verify key hash locally
  Future<void> storeKeyHash(String userId, String password, String salt) async {
    final key = await deriveKey(password, salt: salt);
    final hash = crypto.sha256.convert(key.bytes).toString();
    await _secureStorage.write(key: 'vault_key_hash_$userId', value: hash);
    await _secureStorage.write(key: 'vault_salt_$userId', value: salt);
  }

  Future<bool> verifyKey(String userId, String password) async {
    final salt = await _secureStorage.read(key: 'vault_salt_$userId');
    if (salt == null) return false;
    final key = await deriveKey(password, salt: salt);
    final hash = crypto.sha256.convert(key.bytes).toString();
    final storedHash = await _secureStorage.read(key: 'vault_key_hash_$userId');
    return hash == storedHash;
  }

  // Generate random salt
  String generateSalt() {
    final rand = Random.secure();
    final salt = List<int>.generate(16, (_) => rand.nextInt(256));
    return base64Encode(salt);
  }

  // PBKDF2 implementation
  Uint8List pbkdf2(String password, List<int> salt, int iterations, int keyLength) {
    final pbkdf2 = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64));
    pbkdf2.init(pointy.Pbkdf2Parameters(Uint8List.fromList(salt), iterations, keyLength));
    return pbkdf2.process(utf8.encode(password));
  }

  // Real-time stream of private vault items for a user
  Stream<List<PrivateVaultItemModel>> getItems(String userId) {
    return _firestore
      .collection('private_vault_items')
      .where('userId', isEqualTo: userId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => PrivateVaultItemModel.fromFirestore(doc)).toList());
  }

  Future<void> logAudit({
    required String userId,
    required String action,
    required String itemId,
  }) async {
    await _firestore.collection('vault_audit_logs').add({
      'userId': userId,
      'action': action,
      'itemId': itemId,
      'timestamp': Timestamp.now(),
    });
  }

  Future<void> addItem({
    required String userId,
    required PrivateVaultItemType type,
    required String title,
    required String plainContent,
    required encrypt.Key aesKey,
    required encrypt.IV aesIV,
  }) async {
    final now = DateTime.now();
    final encryptedContent = _encryptContent(plainContent, aesKey, aesIV);
    final docRef = await _firestore.collection('private_vault_items').add({
      'userId': userId,
      'type': type.toString().split('.').last,
      'title': title,
      'encryptedContent': encryptedContent,
      'createdAt': Timestamp.fromDate(now),
      'updatedAt': Timestamp.fromDate(now),
    });
    await logAudit(userId: userId, action: 'add', itemId: docRef.id);
  }

  // Add a new encrypted media item
  Future<void> addMediaItem({
    required String userId,
    required String title,
    required Uint8List fileBytes,
    required String fileExtension,
    required encrypt.Key aesKey,
    required encrypt.IV aesIV,
  }) async {
    final now = DateTime.now();
    // Encrypt file bytes
    final encryptedBytes = _encryptBytes(fileBytes, aesKey, aesIV);
    // Upload to Firebase Storage
    final storagePath = 'private_vault/$userId/${now.millisecondsSinceEpoch}.$fileExtension.enc';
    final ref = _storage.ref().child(storagePath);
    await ref.putData(encryptedBytes);
    // Store metadata in Firestore
    final docRef = await _firestore.collection('private_vault_items').add({
      'userId': userId,
      'type': 'media',
      'title': title,
      'encryptedContent': '',
      'storagePath': storagePath,
      'createdAt': Timestamp.fromDate(now),
      'updatedAt': Timestamp.fromDate(now),
    });
    await logAudit(userId: userId, action: 'add', itemId: docRef.id);
  }

  // Update an existing encrypted item
  Future<void> updateItem({
    required String id,
    required String title,
    required String plainContent,
    required encrypt.Key aesKey,
    required encrypt.IV aesIV,
  }) async {
    final now = DateTime.now();
    final encryptedContent = _encryptContent(plainContent, aesKey, aesIV);
    await _firestore.collection('private_vault_items').doc(id).update({
      'title': title,
      'encryptedContent': encryptedContent,
      'updatedAt': Timestamp.fromDate(now),
    });
  }

  // Delete an item
  Future<void> deleteItem(String id, String userId) async {
    await _firestore.collection('private_vault_items').doc(id).delete();
    await logAudit(userId: userId, action: 'delete', itemId: id);
  }

  // Decrypt content
  String decryptContent(String encryptedContent, encrypt.Key aesKey, encrypt.IV aesIV) {
    final encrypter = encrypt.Encrypter(encrypt.AES(aesKey));
    return encrypter.decrypt64(encryptedContent, iv: aesIV);
  }

  // Download and decrypt media file
  Future<Uint8List> downloadAndDecryptMedia(String storagePath, encrypt.Key aesKey, encrypt.IV aesIV) async {
    final ref = _storage.ref().child(storagePath);
    final encryptedBytes = await ref.getData();
    if (encryptedBytes == null) throw Exception('Failed to download file');
    return _decryptBytes(encryptedBytes, aesKey, aesIV);
  }

  // Internal: Encrypt content
  String _encryptContent(String plainContent, encrypt.Key aesKey, encrypt.IV aesIV) {
    final encrypter = encrypt.Encrypter(encrypt.AES(aesKey));
    return encrypter.encrypt(plainContent, iv: aesIV).base64;
  }

  // Internal: Encrypt bytes
  Uint8List _encryptBytes(Uint8List plainBytes, encrypt.Key aesKey, encrypt.IV aesIV) {
    final encrypter = encrypt.Encrypter(encrypt.AES(aesKey));
    final encrypted = encrypter.encryptBytes(plainBytes, iv: aesIV);
    return encrypted.bytes;
  }

  // Internal: Decrypt bytes
  Uint8List _decryptBytes(Uint8List encryptedBytes, encrypt.Key aesKey, encrypt.IV aesIV) {
    final encrypter = encrypt.Encrypter(encrypt.AES(aesKey));
    final encrypted = encrypt.Encrypted(encryptedBytes);
    return Uint8List.fromList(encrypter.decryptBytes(encrypted, iv: aesIV));
  }

  Future<void> logView(String userId, String itemId) async {
    await logAudit(userId: userId, action: 'view', itemId: itemId);
  }
} 