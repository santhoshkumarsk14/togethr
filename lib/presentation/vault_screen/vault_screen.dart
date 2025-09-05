import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/app_export.dart';
import './widgets/album_tab_widget.dart';
import './widgets/empty_state_widget.dart';
import './widgets/on_this_day_widget.dart';
import './widgets/photo_grid_widget.dart';
import '../../core/firebase_config.dart';
import '../../core/services/private_vault_service.dart';
import '../../core/models/private_vault_item_model.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class VaultScreen extends StatefulWidget {
  const VaultScreen({super.key});

  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  bool _isSelectionMode = false;
  final Set<String> _selectedPhotos = <String>{};
  String _searchQuery = '';
  int _privateVaultCategoryIndex = 0; // 0: All, 1: Notes, 2: Passwords, 3: Media
  int _sortIndex = 0; // 0: Last Modified, 1: A-Z, 2: Type
  String? _selectedTag;
  final TextEditingController _searchController = TextEditingController();

  // Camera related
  List<CameraDescription> _cameras = [];
  CameraController? _cameraController;

  // Firestore collections
  CollectionReference get _photosCollection => FirebaseConfig.firestore.collection('photos');
  CollectionReference get _albumsCollection => FirebaseConfig.firestore.collection('albums');

  // Private Vault state
  String? _vaultPassword;
  bool _vaultUnlocked = false;
  final _secureStorage = const FlutterSecureStorage();
  bool _biometricAvailable = false;
  bool _biometricEnabled = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this); // Add Private Vault tab
    _initializeCamera();
    _checkBiometricAvailability();
    _checkBiometricEnabled();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _initializeCamera() async {
    try {
      if (await _requestCameraPermission()) {
        _cameras = await availableCameras();
        if (_cameras.isNotEmpty) {
          final camera = kIsWeb
              ? _cameras.firstWhere(
                  (c) => c.lensDirection == CameraLensDirection.front,
                  orElse: () => _cameras.first)
              : _cameras.firstWhere(
                  (c) => c.lensDirection == CameraLensDirection.back,
                  orElse: () => _cameras.first);

          _cameraController = CameraController(
              camera, kIsWeb ? ResolutionPreset.medium : ResolutionPreset.high);
          await _cameraController!.initialize();
          await _applySettings();
        }
      }
    } catch (e) {
      debugPrint('Camera initialization error: $e');
    }
  }

  Future<bool> _requestCameraPermission() async {
    if (kIsWeb) return true;
    return (await Permission.camera.request()).isGranted;
  }

  Future<void> _applySettings() async {
    if (_cameraController == null) return;
    try {
      await _cameraController!.setFocusMode(FocusMode.auto);
    } catch (e) {
      debugPrint('Focus mode error: $e');
    }
    if (!kIsWeb) {
      try {
        await _cameraController!.setFlashMode(FlashMode.auto);
      } catch (e) {
        debugPrint('Flash mode error: $e');
      }
    }
  }

  // Firestore photo stream
  Stream<List<Map<String, dynamic>>> get _photosStream => _photosCollection
      .orderBy('uploadDate', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => {...doc.data() as Map<String, dynamic>, 'id': doc.id}).toList());

  // Firestore album stream
  Stream<List<Map<String, dynamic>>> get _albumsStream => _albumsCollection
      .orderBy('name')
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => {...doc.data() as Map<String, dynamic>, 'id': doc.id}).toList());

  // Helper for On This Day
  List<Map<String, dynamic>> _onThisDayMemories(List<Map<String, dynamic>> photos) {
    final today = DateTime.now();
    return photos.where((photo) {
      final uploadDate = (photo['uploadDate'] as Timestamp).toDate();
      final daysDiff = today.difference(uploadDate).inDays;
      return daysDiff >= 365 &&
          uploadDate.month == today.month &&
          uploadDate.day == today.day;
    }).map((photo) {
      final uploadDate = (photo['uploadDate'] as Timestamp).toDate();
      final yearsAgo = (today.difference(uploadDate).inDays / 365).floor();
      return {
        ...photo,
        'yearsAgo': yearsAgo,
      };
    }).toList();
  }

  List<String> _allVaultTags(List<PrivateVaultItemModel> items) {
    final tags = <String>{};
    for (final item in items) {
      tags.addAll(item.tags);
    }
    return tags.toList()..sort();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: Column(
        children: [
          _buildAppBar(),
          _buildSearchBar(),
          _buildTabBar(),
          Expanded(
            child: _buildTabContent(),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
      floatingActionButton:
          _isSelectionMode ? null : _buildFloatingActionButton(),
    );
  }

  Widget _buildAppBar() {
    return SafeArea(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (_isSelectionMode)
              Row(
                children: [
                  GestureDetector(
                    onTap: _exitSelectionMode,
                    child: CustomIconWidget(
                      iconName: 'close',
                      color: AppTheme.textPrimary,
                      size: 6.w,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    '${_selectedPhotos.length} selected',
                    style: AppTheme.lightTheme.textTheme.titleMedium,
                  ),
                ],
              )
            else
              Text(
                'Vault',
                style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            if (_isSelectionMode)
              Row(
                children: [
                  GestureDetector(
                    onTap: _selectedPhotos.isNotEmpty
                        ? _showCreateAlbumModal
                        : null,
                    child: CustomIconWidget(
                      iconName: 'photo_album',
                      color: _selectedPhotos.isNotEmpty
                          ? AppTheme.primary
                          : AppTheme.textMuted,
                      size: 6.w,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  GestureDetector(
                    onTap: _selectedPhotos.isNotEmpty
                        ? _shareSelectedPhotos
                        : null,
                    child: CustomIconWidget(
                      iconName: 'share',
                      color: _selectedPhotos.isNotEmpty
                          ? AppTheme.primary
                          : AppTheme.textMuted,
                      size: 6.w,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  GestureDetector(
                    onTap: _selectedPhotos.isNotEmpty
                        ? _deleteSelectedPhotos
                        : null,
                    child: CustomIconWidget(
                      iconName: 'delete',
                      color: _selectedPhotos.isNotEmpty
                          ? Colors.red
                          : AppTheme.textMuted,
                      size: 6.w,
                    ),
                  ),
                ],
              )
            else
              GestureDetector(
                onTap: _showPhotoUploadOptions,
                child: CustomIconWidget(
                  iconName: 'add_a_photo',
                  color: AppTheme.primary,
                  size: 6.w,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search photos by notes...',
          prefixIcon: Padding(
            padding: EdgeInsets.all(3.w),
            child: CustomIconWidget(
              iconName: 'search',
              color: AppTheme.textSecondary,
              size: 5.w,
            ),
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? GestureDetector(
                  onTap: _clearSearch,
                  child: Padding(
                    padding: EdgeInsets.all(3.w),
                    child: CustomIconWidget(
                      iconName: 'clear',
                      color: AppTheme.textSecondary,
                      size: 5.w,
                    ),
                  ),
                )
              : null,
        ),
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      child: TabBar(
        controller: _tabController,
        tabs: const [
          Tab(text: 'All Photos'),
          Tab(text: 'Albums'),
          Tab(text: 'Favorites'),
          Tab(text: 'Private Vault'),
        ],
      ),
    );
  }

  Widget _buildTabContent() {
    return TabBarView(
      controller: _tabController,
      children: [
        _buildAllPhotosTab(),
        _buildAlbumsTab(),
        _buildFavoritesTab(),
        _buildPrivateVaultTab(),
      ],
    );
  }

  Widget _buildAllPhotosTab() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _photosStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }
        final photos = snapshot.data ?? [];
        final filteredPhotos = _searchQuery.isNotEmpty
            ? photos.where((photo) => (photo['note'] as String).toLowerCase().contains(_searchQuery.toLowerCase())).toList()
            : photos;
        final memories = _onThisDayMemories(filteredPhotos);
        if (filteredPhotos.isEmpty && _searchQuery.isEmpty) {
      return CustomScrollView(
        slivers: [
          EmptyStateWidget(
            title: 'No Photos Yet',
                subtitle: 'Start capturing your memories together by adding your first photo.',
            buttonText: 'Add Photo',
            onButtonPressed: _showPhotoUploadOptions,
            iconName: 'photo_camera',
          ),
        ],
      );
    }
        if (filteredPhotos.isEmpty && _searchQuery.isNotEmpty) {
      return CustomScrollView(
        slivers: [
          EmptyStateWidget(
            title: 'No Results Found',
                subtitle: 'Try searching with different keywords or check your spelling.',
            buttonText: 'Clear Search',
            onButtonPressed: _clearSearch,
            iconName: 'search_off',
          ),
        ],
      );
    }
    return RefreshIndicator(
      onRefresh: _refreshPhotos,
      child: CustomScrollView(
        slivers: [
          if (memories.isNotEmpty && _searchQuery.isEmpty)
            OnThisDayWidget(
              memories: memories,
              onMemoryTap: _openPhotoViewer,
            ),
          PhotoGridWidget(
                photos: filteredPhotos,
            onPhotoTap: _handlePhotoTap,
            onPhotoLongPress: _handlePhotoLongPress,
            isSelectionMode: _isSelectionMode,
            selectedPhotos: _selectedPhotos,
          ),
        ],
      ),
        );
      },
    );
  }

  Widget _buildAlbumsTab() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _albumsStream,
      builder: (context, snapshot) {
        final albums = snapshot.data ?? [];
        if (albums.isEmpty) {
      return CustomScrollView(
        slivers: [
          EmptyStateWidget(
            title: 'No Albums Yet',
                subtitle: 'Create your first album to organize your photos by events or themes.',
            buttonText: 'Create Album',
            onButtonPressed: _showCreateAlbumModal,
            iconName: 'photo_album',
          ),
        ],
      );
    }
    return CustomScrollView(
      slivers: [
        AlbumTabWidget(
              albums: albums,
          onAlbumTap: _openAlbum,
        ),
      ],
        );
      },
    );
  }

  Widget _buildFavoritesTab() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _photosStream,
      builder: (context, snapshot) {
        final photos = snapshot.data ?? [];
        final favoritePhotos = photos.where((photo) => photo['isFavorite'] == true).toList();
    if (favoritePhotos.isEmpty) {
      return CustomScrollView(
        slivers: [
          EmptyStateWidget(
            title: 'No Favorites Yet',
                subtitle: 'Mark photos as favorites to easily find your most cherished memories.',
            buttonText: 'View All Photos',
            onButtonPressed: () => _tabController.animateTo(0),
            iconName: 'favorite_border',
          ),
        ],
      );
    }
    return CustomScrollView(
      slivers: [
        PhotoGridWidget(
          photos: favoritePhotos,
          onPhotoTap: _handlePhotoTap,
          onPhotoLongPress: _handlePhotoLongPress,
          isSelectionMode: _isSelectionMode,
          selectedPhotos: _selectedPhotos,
        ),
      ],
        );
      },
    );
  }

  Widget _buildPrivateVaultTab() {
    final userId = FirebaseAuth.instance.currentUser?.uid ?? 'anonymous';
    if (!_vaultUnlocked) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => _promptForVaultPassword(context, userId),
              child: const Text('Unlock Private Vault'),
            ),
            if (_biometricAvailable && _biometricEnabled)
              ElevatedButton.icon(
                onPressed: () => _tryBiometricUnlock(userId),
                icon: const Icon(Icons.fingerprint),
                label: const Text('Unlock with Biometrics'),
              ),
          ],
        ),
      );
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search vault items...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _searchQuery = v),
                ),
              ),
              const SizedBox(width: 8),
              DropdownButton<int>(
                value: _privateVaultCategoryIndex,
                items: const [
                  DropdownMenuItem(value: 0, child: Text('All')),
                  DropdownMenuItem(value: 1, child: Text('Notes')),
                  DropdownMenuItem(value: 2, child: Text('Passwords')),
                  DropdownMenuItem(value: 3, child: Text('Media')),
                ],
                onChanged: (v) => setState(() => _privateVaultCategoryIndex = v ?? 0),
              ),
              const SizedBox(width: 8),
              DropdownButton<int>(
                value: _sortIndex,
                items: const [
                  DropdownMenuItem(value: 0, child: Text('Last Modified')),
                  DropdownMenuItem(value: 1, child: Text('A-Z')),
                  DropdownMenuItem(value: 2, child: Text('Type')),
                ],
                onChanged: (v) => setState(() => _sortIndex = v ?? 0),
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<List<PrivateVaultItemModel>>(
            stream: PrivateVaultService().getItems(userId),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              var items = snapshot.data!;
              final allTags = _allVaultTags(items);
              if (_searchQuery.isNotEmpty) {
                items = items.where((i) => i.title.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
              }
              if (_privateVaultCategoryIndex == 1) {
                items = items.where((i) => i.type == PrivateVaultItemType.note).toList();
              } else if (_privateVaultCategoryIndex == 2) {
                items = items.where((i) => i.type == PrivateVaultItemType.password).toList();
              } else if (_privateVaultCategoryIndex == 3) {
                items = items.where((i) => i.type == PrivateVaultItemType.media).toList();
              }
              if (_selectedTag != null && _selectedTag!.isNotEmpty) {
                items = items.where((i) => i.tags.contains(_selectedTag)).toList();
              }
              // Sorting
              if (_sortIndex == 0) {
                items.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
              } else if (_sortIndex == 1) {
                items.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
              } else if (_sortIndex == 2) {
                items.sort((a, b) => a.type.index.compareTo(b.type.index));
              }
              if (items.isEmpty) {
                return const Center(child: Text('No items found.'));
              }
              return Column(
                children: [
                  if (allTags.isNotEmpty)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: const Text('All Tags'),
                            selected: _selectedTag == null,
                            onSelected: (_) => setState(() => _selectedTag = null),
                          ),
                          ...allTags.map((tag) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: ChoiceChip(
                              label: Text(tag),
                              selected: _selectedTag == tag,
                              onSelected: (_) => setState(() => _selectedTag = tag),
                            ),
                          )),
                        ],
                      ),
                    ),
                  Expanded(
                    child: ListView(
                      children: items.map((item) {
                        if (item.type == PrivateVaultItemType.media) {
                          return ListTile(
                            title: Text(item.title),
                            leading: const Icon(Icons.image),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Last modified: ${item.updatedAt}'),
                                if (item.tags.isNotEmpty)
                                  Wrap(
                                    spacing: 4,
                                    children: item.tags.map((t) => Chip(label: Text(t))).toList(),
                                  ),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit),
                                  tooltip: 'Edit Tags',
                                  onPressed: () => _showEditTagsModal(item),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () async {
                                    await PrivateVaultService().deleteItem(item.id, userId);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Media deleted.')),
                                    );
              },
            ),
          ],
        ),
                            onTap: () async {
                              try {
                                // Use derived key/IV from password
                                final key = encrypt.Key.fromUtf8(_vaultPassword!.padRight(32, '0').substring(0, 32));
                                final iv = encrypt.IV.fromLength(16);
                                final bytes = await PrivateVaultService().downloadAndDecryptMedia(
                                  item.storagePath!, key, iv);
                                _showDecryptedMedia(context, bytes, item.title);
                                await PrivateVaultService().logView(userId, item.id);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Failed to decrypt media: ${e.toString()}')),
                                );
                              }
                            },
                          );
                        } else {
                          final isPassword = item.type == PrivateVaultItemType.password;
                          return ListTile(
                            title: Text(item.title),
                            leading: Icon(isPassword ? Icons.lock : Icons.note),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Last modified: ${item.updatedAt}'),
                                if (item.tags.isNotEmpty)
                                  Wrap(
                                    spacing: 4,
                                    children: item.tags.map((t) => Chip(label: Text(t))).toList(),
                                  ),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit),
                                  tooltip: 'Edit Tags',
                                  onPressed: () => _showEditTagsModal(item),
                                ),
                                if (isPassword)
                                  IconButton(
                                    icon: const Icon(Icons.copy),
                                    onPressed: () async {
                                      String? decrypted;
                                      try {
                                        if (_vaultPassword != null) {
                                          final salt = await _secureStorage.read(key: 'vault_salt_${userId}');
                                          final aesKey = await PrivateVaultService().deriveKey(_vaultPassword!, salt: salt);
                                          final aesIV = encrypt.IV.fromLength(16);
                                          decrypted = PrivateVaultService().decryptContent(item.encryptedContent, aesKey, aesIV);
                                        }
                                      } catch (e) {
                                        decrypted = '[Decryption failed]';
                                      }
                                      if (decrypted != null && decrypted.isNotEmpty) {
                                        Clipboard.setData(ClipboardData(text: decrypted));
                                      }
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Password copied to clipboard. Be careful where you paste it!')),
                                      );
                                    },
                                  ),
                                IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () async {
                                    await PrivateVaultService().deleteItem(item.id, userId);
    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(isPassword ? 'Password deleted.' : 'Note deleted.')),
                                    );
                                  },
                                ),
                              ],
                            ),
                            onTap: () async {
                              await PrivateVaultService().logView(userId, item.id);
                              String? decryptedContent;
                              try {
                                if (_vaultPassword != null) {
                                  final salt = await _secureStorage.read(key: 'vault_salt_${userId}');
                                  final aesKey = await PrivateVaultService().deriveKey(_vaultPassword!, salt: salt);
                                  final aesIV = encrypt.IV.fromLength(16);
                                  decryptedContent = PrivateVaultService().decryptContent(item.encryptedContent, aesKey, aesIV);
                                }
                              } catch (e) {
                                decryptedContent = '[Decryption failed]';
                              }
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: Text(item.title),
                                  content: SelectableText(decryptedContent ?? ''),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('Close'),
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        }
                      }).toList(),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }


  void _showDecryptedMedia(BuildContext context, Uint8List bytes, String title) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Image.memory(bytes),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _promptForVaultPassword(BuildContext context, String userId) async {
    final passwordController = TextEditingController();
    final confirmController = TextEditingController();
    final isFirstUse = await _secureStorage.read(key: 'vault_key_hash_$userId') == null;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(isFirstUse ? 'Set Vault Password' : 'Enter Vault Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: passwordController,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            if (isFirstUse)
              TextField(
                controller: confirmController,
                decoration: const InputDecoration(labelText: 'Confirm Password'),
                obscureText: true,
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final password = passwordController.text;
              if (isFirstUse) {
                if (password != confirmController.text || password.isEmpty) return;
                final salt = PrivateVaultService().generateSalt();
                await PrivateVaultService().storeKeyHash(userId, password, salt);
    setState(() {
                  _vaultPassword = password;
                  _vaultUnlocked = true;
                });
                Navigator.pop(context);
                if (_biometricAvailable) {
                  final enable = await _showEnableBiometricDialog(context);
                  if (enable) {
                    await _secureStorage.write(key: 'vault_biometric_enabled_$userId', value: 'true');
                    await _secureStorage.write(key: 'vault_aes_key_$userId', value: password); // Store key for demo; in production, store derived key securely
                    setState(() { _biometricEnabled = true; });
                  }
                }
              } else {
                final ok = await PrivateVaultService().verifyKey(userId, password);
                if (ok) {
                  setState(() {
                    _vaultPassword = password;
                    _vaultUnlocked = true;
                  });
                  Navigator.pop(context);
                }
              }
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<bool> _showEnableBiometricDialog(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enable Biometric Unlock?'),
        content: const Text('Would you like to enable fingerprint or FaceID unlock for your Private Vault?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Yes')),
        ],
      ),
    ) ?? false;
  }

  void _showEditTagsModal(PrivateVaultItemModel item) {
    final tagController = TextEditingController();
    final tags = List<String>.from(item.tags);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Tags'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: 4,
              children: tags.map((t) => Chip(
                label: Text(t),
                onDeleted: () => setState(() => tags.remove(t)),
              )).toList(),
            ),
            TextField(
              controller: tagController,
              decoration: const InputDecoration(labelText: 'Add tag'),
              onSubmitted: (v) {
                if (v.isNotEmpty && !tags.contains(v)) {
                  setState(() => tags.add(v));
                  tagController.clear();
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await FirebaseConfig.firestore.collection('private_vault_items').doc(item.id).update({'tags': tags});
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // MISSING METHODS AND GETTERS STUBS
  Future<void> _checkBiometricAvailability() async {
    final localAuth = LocalAuthentication();
    _biometricAvailable = await localAuth.canCheckBiometrics;
    setState(() {});
  }
  Future<void> _checkBiometricEnabled() async {
    final userId = FirebaseAuth.instance.currentUser?.uid ?? 'anonymous';
    final enabled = await _secureStorage.read(key: 'vault_biometric_enabled_$userId');
    _biometricEnabled = enabled == 'true';
    setState(() {});
  }
  Widget _buildBottomNavigationBar() {
    return BottomNavigationBar(
      currentIndex: _tabController.index,
      onTap: (index) => _tabController.animateTo(index),
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.photo),
          label: 'Photos',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.photo_album),
          label: 'Albums',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.favorite),
          label: 'Favorites',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.lock),
          label: 'Vault',
        ),
      ],
    );
  }
  Widget _buildFloatingActionButton() {
    return FloatingActionButton(
      onPressed: _showPhotoUploadOptions,
      child: const Icon(Icons.add_a_photo),
    );
  }
  void _exitSelectionMode() {
    setState(() {
      _isSelectionMode = false;
      _selectedPhotos.clear();
    });
  }
  void _showCreateAlbumModal() {
    final nameController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Album'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(hintText: 'Album name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty) {
                await _albumsCollection.add({
                  'name': nameController.text,
                  'createdAt': Timestamp.now(),
                  'photoIds': _selectedPhotos.toList(),
                });
                Navigator.pop(context);
                _exitSelectionMode();
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
  void _shareSelectedPhotos() {
    // For now, just show a snackbar. In a real app, you'd implement sharing functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sharing ${_selectedPhotos.length} photos')),
    );
    _exitSelectionMode();
  }
  void _deleteSelectedPhotos() async {
    for (final photoId in _selectedPhotos) {
      await _photosCollection.doc(photoId).delete();
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Deleted ${_selectedPhotos.length} photos')),
    );
    _exitSelectionMode();
  }
  void _showPhotoUploadOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(context);
                _takePhoto();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickFromGallery();
              },
            ),
          ],
        ),
      ),
    );
  }
  void _clearSearch() {
    setState(() {
      _searchQuery = '';
      _searchController.clear();
    });
  }
  Future<void> _refreshPhotos() async {
    // The stream will automatically refresh, but we can add a delay for UX
    await Future.delayed(const Duration(seconds: 1));
  }
  void _openPhotoViewer(dynamic photo) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.network(photo['url']),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(photo['note'] ?? ''),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  icon: Icon(
                    photo['isFavorite'] ? Icons.favorite : Icons.favorite_border,
                    color: photo['isFavorite'] ? Colors.red : null,
                  ),
                  onPressed: () async {
                    await _photosCollection.doc(photo['id']).update({
                      'isFavorite': !photo['isFavorite'],
                    });
                    Navigator.pop(context);
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    Navigator.pop(context);
                    _showEditNoteDialog(photo);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  void _handlePhotoTap(dynamic photo) {
    if (_isSelectionMode) {
      setState(() {
        if (_selectedPhotos.contains(photo['id'])) {
          _selectedPhotos.remove(photo['id']);
        } else {
          _selectedPhotos.add(photo['id']);
        }
      });
    } else {
      _openPhotoViewer(photo);
    }
  }
  void _handlePhotoLongPress(dynamic photo) {
    if (!_isSelectionMode) {
      setState(() {
        _isSelectionMode = true;
        _selectedPhotos.add(photo['id']);
      });
    }
  }
  void _openAlbum(dynamic album) {
    // For now, just show album details. In a real app, you'd navigate to album view
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(album['name']),
        content: Text('Album contains ${album['photoIds']?.length ?? 0} photos'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
  Future<void> _tryBiometricUnlock(String userId) async {
    final localAuth = LocalAuthentication();
    final authenticated = await localAuth.authenticate(
      localizedReason: 'Unlock Private Vault',
      options: const AuthenticationOptions(biometricOnly: true),
    );

    if (authenticated) {
      final password = await _secureStorage.read(key: 'vault_aes_key_$userId');
      if (password != null) {
        setState(() {
          _vaultPassword = password;
          _vaultUnlocked = true;
        });
      }
    }
  }

  Future<void> _takePhoto() async {
    if (_cameraController == null) return;

    try {
      final image = await _cameraController!.takePicture();
      await _uploadPhoto(File(image.path));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to take photo: $e')),
      );
    }
  }

  Future<void> _pickFromGallery() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      await _uploadPhoto(File(pickedFile.path));
    }
  }

  Future<void> _uploadPhoto(File file) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final storageRef = FirebaseStorage.instance.ref().child('photos/$fileName');

      final uploadTask = storageRef.putFile(file);
      final snapshot = await uploadTask.whenComplete(() => {});
      final downloadUrl = await snapshot.ref.getDownloadURL();

      await _photosCollection.add({
        'url': downloadUrl,
        'uploadDate': Timestamp.now(),
        'note': '',
        'isFavorite': false,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Photo uploaded successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to upload photo: $e')),
      );
    }
  }

  void _showEditNoteDialog(dynamic photo) {
    final noteController = TextEditingController(text: photo['note'] ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Note'),
        content: TextField(
          controller: noteController,
          decoration: const InputDecoration(hintText: 'Add a note...'),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await _photosCollection.doc(photo['id']).update({
                'note': noteController.text,
              });
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class AddPrivateVaultItemModal extends StatefulWidget {
  final Future<void> Function(String title, String content) onAdd;
  const AddPrivateVaultItemModal({required this.onAdd, super.key});

  @override
  State<AddPrivateVaultItemModal> createState() => _AddPrivateVaultItemModalState();
}

class _AddPrivateVaultItemModalState extends State<AddPrivateVaultItemModal> {
  final _formKey = GlobalKey<FormState>();
  String _title = '';
  String _content = '';
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 16, right: 16, top: 24),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Add Private Item', style: Theme.of(context).textTheme.titleLarge),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Title'),
              onChanged: (v) => _title = v,
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Content'),
              onChanged: (v) => _content = v,
              maxLines: 3,
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            _isSubmitting
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _submit,
                    child: const Text('Add'),
                  ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    await widget.onAdd(_title, _content);
    setState(() => _isSubmitting = false);
  }
}
