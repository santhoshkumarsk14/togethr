import 'dart:convert';
import 'dart:math';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';
import 'package:mysql_client/mysql_client.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:bcrypt/bcrypt.dart';

const String jwtSecret = 'your-secret-key'; // Change this to a secure key

class DatabaseService {
  late MySQLConnection conn;

  Future<void> connect() async {
    conn = await MySQLConnection.createConnection(
      host: 'localhost',
      port: 3306,
      userName: 'root',
      password: 'root',
      databaseName: 'togethr_db',
    );
    await conn.connect();
    print('Connected to MySQL');
  }

  Future<void> createTables() async {
    await conn.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id INT AUTO_INCREMENT PRIMARY KEY,
        email VARCHAR(255) UNIQUE NOT NULL,
        password_hash VARCHAR(255) NOT NULL,
        display_name VARCHAR(255),
        couple_code VARCHAR(10),
        partner_id INT,
        onboarding_completed BOOLEAN DEFAULT FALSE,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    ''');
    print('Users table created or already exists');

    await conn.execute('''
      CREATE TABLE IF NOT EXISTS relationships (
        id INT AUTO_INCREMENT PRIMARY KEY,
        couple_id VARCHAR(255) UNIQUE NOT NULL,
        anniversary_date DATE,
        relationship_status VARCHAR(255),
        relationship_type VARCHAR(255),
        cover_photo_url VARCHAR(500),
        bio TEXT,
        preferences JSON,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
      )
    ''');
    print('Relationships table created or already exists');
  }

  Future<void> close() async {
    await conn.close();
  }
}

class AuthService {
  final DatabaseService db;

  AuthService(this.db);

  Future<Map<String, dynamic>?> signup(String email, String password, String displayName) async {
    try {
      // Check if user exists
      var result = await db.conn.execute('SELECT id FROM users WHERE email = :email', {'email': email});
      if (result.rows.isNotEmpty) {
        throw Exception('User already exists');
      }

      // Hash password
      String hashedPassword = BCrypt.hashpw(password, BCrypt.gensalt());

      // Insert user
      await db.conn.execute(
        'INSERT INTO users (email, password_hash, display_name) VALUES (:email, :password, :display_name)',
        {'email': email, 'password': hashedPassword, 'display_name': displayName}
      );

      // Get user id
      result = await db.conn.execute('SELECT id FROM users WHERE email = :email', {'email': email});
      int userId = int.parse(result.rows.first.colByName('id')!);

      // Generate JWT
      final jwt = JWT({'userId': userId, 'email': email});
      String token = jwt.sign(SecretKey(jwtSecret));

      return {'token': token, 'user': {'id': userId, 'email': email, 'display_name': displayName}};
    } catch (e) {
      throw Exception('Signup failed: $e');
    }
  }

  Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      // Get user
      var result = await db.conn.execute('SELECT * FROM users WHERE email = :email', {'email': email});
      if (result.rows.isEmpty) {
        throw Exception('User not found');
      }

      var row = result.rows.first;
      String hashedPassword = row.colByName('password_hash')!;

      // Verify password
      if (!BCrypt.checkpw(password, hashedPassword)) {
        throw Exception('Invalid password');
      }

      int userId = int.parse(row.colByName('id')!);
      String displayName = row.colByName('display_name') ?? '';

      // Generate JWT
      final jwt = JWT({'userId': userId, 'email': email});
      String token = jwt.sign(SecretKey(jwtSecret));

      return {'token': token, 'user': {'id': userId, 'email': email, 'display_name': displayName}};
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }
}

class RelationshipService {
  final DatabaseService db;

  RelationshipService(this.db);

  Future<String> createCoupleCode(int userId) async {
    try {
      final code = _generateCoupleCode();
      await db.conn.execute(
        'UPDATE users SET couple_code = :code WHERE id = :userId',
        {'code': code, 'userId': userId}
      );
      return code;
    } catch (e) {
      throw Exception('Failed to create couple code: $e');
    }
  }

  Future<Map<String, dynamic>?> joinWithCode(String code, int userId) async {
    try {
      // Find user with the code
      var result = await db.conn.execute('SELECT id FROM users WHERE couple_code = :code', {'code': code});
      if (result.rows.isEmpty) {
        throw Exception('Invalid couple code');
      }

      int partnerId = int.parse(result.rows.first.colByName('id')!);

      if (partnerId == userId) {
        throw Exception('Cannot pair with yourself');
      }

      // Update both users
      await db.conn.execute(
        'UPDATE users SET partner_id = :partnerId, couple_code = NULL WHERE id = :userId',
        {'partnerId': partnerId, 'userId': userId}
      );
      await db.conn.execute(
        'UPDATE users SET partner_id = :userId, couple_code = NULL WHERE id = :partnerId',
        {'userId': userId, 'partnerId': partnerId}
      );

      // Get partner info
      result = await db.conn.execute('SELECT id, email, display_name FROM users WHERE id = :partnerId', {'partnerId': partnerId});
      var row = result.rows.first;

      return {
        'id': row.colByName('id'),
        'email': row.colByName('email'),
        'display_name': row.colByName('display_name')
      };
    } catch (e) {
      throw Exception('Failed to join with code: $e');
    }
  }

  Future<Map<String, dynamic>?> getRelationship(String coupleId) async {
    try {
      var result = await db.conn.execute('SELECT * FROM relationships WHERE couple_id = :coupleId', {'coupleId': coupleId});
      if (result.rows.isEmpty) {
        return null;
      }

      var row = result.rows.first;
      return {
        'id': row.colByName('id'),
        'coupleId': row.colByName('couple_id'),
        'anniversaryDate': row.colByName('anniversary_date'),
        'relationshipStatus': row.colByName('relationship_status'),
        'relationshipType': row.colByName('relationship_type'),
        'coverPhotoUrl': row.colByName('cover_photo_url'),
        'bio': row.colByName('bio'),
        'preferences': row.colByName('preferences'),
        'createdAt': row.colByName('created_at'),
        'updatedAt': row.colByName('updated_at')
      };
    } catch (e) {
      throw Exception('Failed to get relationship: $e');
    }
  }

  Future<Map<String, dynamic>> createOrUpdateRelationship({
    required String coupleId,
    DateTime? anniversaryDate,
    String? relationshipStatus,
    String? relationshipType,
    String? coverPhotoUrl,
    String? bio,
    Map<String, dynamic>? preferences,
  }) async {
    try {
      var result = await db.conn.execute('SELECT id FROM relationships WHERE couple_id = :coupleId', {'coupleId': coupleId});
      bool exists = result.rows.isNotEmpty;

      if (exists) {
        // Update
        await db.conn.execute('''
          UPDATE relationships SET
            anniversary_date = :anniversaryDate,
            relationship_status = :relationshipStatus,
            relationship_type = :relationshipType,
            cover_photo_url = :coverPhotoUrl,
            bio = :bio,
            preferences = :preferences,
            updated_at = NOW()
          WHERE couple_id = :coupleId
        ''', {
          'anniversaryDate': anniversaryDate?.toIso8601String().split('T')[0],
          'relationshipStatus': relationshipStatus,
          'relationshipType': relationshipType,
          'coverPhotoUrl': coverPhotoUrl,
          'bio': bio,
          'preferences': jsonEncode(preferences ?? {}),
          'coupleId': coupleId
        });
      } else {
        // Insert
        await db.conn.execute('''
          INSERT INTO relationships (
            couple_id, anniversary_date, relationship_status, relationship_type,
            cover_photo_url, bio, preferences
          ) VALUES (
            :coupleId, :anniversaryDate, :relationshipStatus, :relationshipType,
            :coverPhotoUrl, :bio, :preferences
          )
        ''', {
          'coupleId': coupleId,
          'anniversaryDate': anniversaryDate?.toIso8601String().split('T')[0],
          'relationshipStatus': relationshipStatus,
          'relationshipType': relationshipType,
          'coverPhotoUrl': coverPhotoUrl,
          'bio': bio,
          'preferences': jsonEncode(preferences ?? {})
        });
      }

      return await getRelationship(coupleId) ?? {};
    } catch (e) {
      throw Exception('Failed to save relationship: $e');
    }
  }

  Future<void> markOnboardingCompleted(int userId) async {
    try {
      await db.conn.execute(
        'UPDATE users SET onboarding_completed = TRUE WHERE id = :userId',
        {'userId': userId}
      );
    } catch (e) {
      throw Exception('Failed to mark onboarding completed: $e');
    }
  }

  Future<Map<String, dynamic>> getOnboardingProgress(int userId) async {
    try {
      var result = await db.conn.execute('SELECT partner_id, onboarding_completed FROM users WHERE id = :userId', {'userId': userId});
      if (result.rows.isEmpty) return {};

      var row = result.rows.first;
      bool hasPartner = row.colByName('partner_id') != null;
      bool onboardingCompleted = row.colByName('onboarding_completed') == '1';

      String? coupleId;
      if (hasPartner) {
        int partnerId = int.parse(row.colByName('partner_id')!);
        coupleId = _generateCoupleId(userId, partnerId);
      }

      bool hasRelationshipProfile = coupleId != null && await getRelationship(coupleId) != null;

      return {
        'hasAccount': true,
        'hasPartner': hasPartner,
        'hasRelationshipProfile': hasRelationshipProfile,
        'onboardingCompleted': onboardingCompleted
      };
    } catch (e) {
      return {};
    }
  }

  String _generateCoupleCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random.secure();
    return List.generate(6, (index) => chars[random.nextInt(chars.length)]).join();
  }

  String _generateCoupleId(int userId1, int userId2) {
    final ids = [userId1, userId2]..sort();
    return '${ids[0]}_${ids[1]}';
  }
}

void main() async {
  final db = DatabaseService();
  await db.connect();
  await db.createTables();

  final authService = AuthService(db);
  final relationshipService = RelationshipService(db);

  final router = Router();

  // Auth routes
  router.post('/signup', (Request request) async {
    try {
      final body = await request.readAsString();
      final data = jsonDecode(body);
      final result = await authService.signup(data['email'], data['password'], data['display_name']);
      return Response.ok(jsonEncode(result), headers: {'content-type': 'application/json'});
    } catch (e) {
      return Response(400, body: jsonEncode({'error': e.toString()}), headers: {'content-type': 'application/json'});
    }
  });

  router.post('/login', (Request request) async {
    try {
      final body = await request.readAsString();
      final data = jsonDecode(body);
      final result = await authService.login(data['email'], data['password']);
      return Response.ok(jsonEncode(result), headers: {'content-type': 'application/json'});
    } catch (e) {
      return Response(400, body: jsonEncode({'error': e.toString()}), headers: {'content-type': 'application/json'});
    }
  });

  // Relationship routes
  router.post('/create-couple-code', (Request request) async {
    try {
      final body = await request.readAsString();
      final data = jsonDecode(body);
      final result = await relationshipService.createCoupleCode(data['userId']);
      return Response.ok(jsonEncode({'code': result}), headers: {'content-type': 'application/json'});
    } catch (e) {
      return Response(400, body: jsonEncode({'error': e.toString()}), headers: {'content-type': 'application/json'});
    }
  });

  router.post('/join-with-code', (Request request) async {
    try {
      final body = await request.readAsString();
      final data = jsonDecode(body);
      final result = await relationshipService.joinWithCode(data['code'], data['userId']);
      return Response.ok(jsonEncode(result), headers: {'content-type': 'application/json'});
    } catch (e) {
      return Response(400, body: jsonEncode({'error': e.toString()}), headers: {'content-type': 'application/json'});
    }
  });

  router.get('/relationship/<coupleId>', (Request request, String coupleId) async {
    try {
      final result = await relationshipService.getRelationship(coupleId);
      if (result == null) {
        return Response(404, body: jsonEncode({'error': 'Relationship not found'}), headers: {'content-type': 'application/json'});
      }
      return Response.ok(jsonEncode(result), headers: {'content-type': 'application/json'});
    } catch (e) {
      return Response(400, body: jsonEncode({'error': e.toString()}), headers: {'content-type': 'application/json'});
    }
  });

  router.post('/relationship', (Request request) async {
    try {
      final body = await request.readAsString();
      final data = jsonDecode(body);
      final result = await relationshipService.createOrUpdateRelationship(
        coupleId: data['coupleId'],
        anniversaryDate: data['anniversaryDate'] != null ? DateTime.parse(data['anniversaryDate']) : null,
        relationshipStatus: data['relationshipStatus'],
        relationshipType: data['relationshipType'],
        coverPhotoUrl: data['coverPhotoUrl'],
        bio: data['bio'],
        preferences: data['preferences'],
      );
      return Response.ok(jsonEncode(result), headers: {'content-type': 'application/json'});
    } catch (e) {
      return Response(400, body: jsonEncode({'error': e.toString()}), headers: {'content-type': 'application/json'});
    }
  });

  router.post('/mark-onboarding-completed', (Request request) async {
    try {
      final body = await request.readAsString();
      final data = jsonDecode(body);
      await relationshipService.markOnboardingCompleted(data['userId']);
      return Response.ok(jsonEncode({'success': true}), headers: {'content-type': 'application/json'});
    } catch (e) {
      return Response(400, body: jsonEncode({'error': e.toString()}), headers: {'content-type': 'application/json'});
    }
  });

  router.get('/onboarding-progress/<userId>', (Request request, String userId) async {
    try {
      final result = await relationshipService.getOnboardingProgress(int.parse(userId));
      return Response.ok(jsonEncode(result), headers: {'content-type': 'application/json'});
    } catch (e) {
      return Response(400, body: jsonEncode({'error': e.toString()}), headers: {'content-type': 'application/json'});
    }
  });

  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addHandler(router);

  final server = await shelf_io.serve(handler, 'localhost', 8080);
  print('Server running on http://localhost:8080');
}