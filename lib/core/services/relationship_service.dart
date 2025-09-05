import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/relationship_model.dart';

class RelationshipService {
  static final RelationshipService _instance = RelationshipService._internal();
  factory RelationshipService() => _instance;
  RelationshipService._internal();

  static const String baseUrl = 'http://localhost:8080';

  // Create or update relationship profile
  Future<RelationshipModel> createOrUpdateRelationship({
    required String coupleId,
    DateTime? anniversaryDate,
    String? relationshipStatus,
    String? relationshipType,
    String? coverPhotoUrl,
    String? bio,
    Map<String, dynamic>? preferences,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/relationship'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'coupleId': coupleId,
          'anniversaryDate': anniversaryDate?.toIso8601String(),
          'relationshipStatus': relationshipStatus,
          'relationshipType': relationshipType,
          'coverPhotoUrl': coverPhotoUrl,
          'bio': bio,
          'preferences': preferences ?? {},
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return RelationshipModel(
          id: data['id'].toString(),
          coupleId: data['coupleId'],
          anniversaryDate: data['anniversaryDate'] != null ? DateTime.parse(data['anniversaryDate']) : null,
          relationshipStatus: data['relationshipStatus'],
          relationshipType: data['relationshipType'],
          coverPhotoUrl: data['coverPhotoUrl'],
          bio: data['bio'],
          preferences: data['preferences'] ?? {},
          createdAt: DateTime.parse(data['createdAt']),
          updatedAt: DateTime.parse(data['updatedAt']),
        );
      } else {
        throw Exception('Failed to save relationship');
      }
    } catch (e) {
      throw Exception('Failed to save relationship: $e');
    }
  }

  // Get relationship profile
  Future<RelationshipModel?> getRelationship(String coupleId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/relationship/$coupleId'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return RelationshipModel(
          id: data['id'].toString(),
          coupleId: data['coupleId'],
          anniversaryDate: data['anniversaryDate'] != null ? DateTime.parse(data['anniversaryDate']) : null,
          relationshipStatus: data['relationshipStatus'],
          relationshipType: data['relationshipType'],
          coverPhotoUrl: data['coverPhotoUrl'],
          bio: data['bio'],
          preferences: data['preferences'] ?? {},
          createdAt: DateTime.parse(data['createdAt']),
          updatedAt: DateTime.parse(data['updatedAt']),
        );
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to get relationship');
      }
    } catch (e) {
      throw Exception('Failed to get relationship: $e');
    }
  }

  // Stream relationship profile (simplified - returns current state)
  Future<RelationshipModel?> relationshipStream(String coupleId) async {
    return await getRelationship(coupleId);
  }

  // Update cover photo
  Future<void> updateCoverPhoto(String coupleId, String photoUrl) async {
    try {
      await createOrUpdateRelationship(
        coupleId: coupleId,
        coverPhotoUrl: photoUrl,
      );
    } catch (e) {
      throw Exception('Failed to update cover photo: $e');
    }
  }

  // Update relationship preferences
  Future<void> updatePreferences(String coupleId, Map<String, dynamic> preferences) async {
    try {
      await createOrUpdateRelationship(
        coupleId: coupleId,
        preferences: preferences,
      );
    } catch (e) {
      throw Exception('Failed to update preferences: $e');
    }
  }

  // Delete relationship profile (not implemented in server yet)
  Future<void> deleteRelationship(String coupleId) async {
    // For now, just update with empty data
    try {
      await createOrUpdateRelationship(coupleId: coupleId);
    } catch (e) {
      throw Exception('Failed to delete relationship: $e');
    }
  }

  // Get relationship statistics
  Future<Map<String, dynamic>> getRelationshipStats(String coupleId) async {
    try {
      final relationship = await getRelationship(coupleId);
      if (relationship == null) return {};

      final now = DateTime.now();
      final anniversary = relationship.anniversaryDate;

      int? daysTogether;
      if (anniversary != null) {
        daysTogether = now.difference(anniversary).inDays;
      }

      return {
        'daysTogether': daysTogether,
        'hasCoverPhoto': relationship.hasCoverPhoto,
        'isComplete': relationship.isComplete,
        'relationshipStatus': relationship.relationshipStatus,
        'relationshipType': relationship.relationshipType,
      };
    } catch (e) {
      throw Exception('Failed to get relationship stats: $e');
    }
  }
}