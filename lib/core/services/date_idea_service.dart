import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/date_idea_model.dart';
import '../firebase_config.dart';

class DateIdeaService {
  final _firestore = FirebaseConfig.firestore;
  final _auth = FirebaseConfig.auth;

  Stream<List<DateIdeaModel>> getDateIdeas() {
    return _firestore
      .collection('date_ideas')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => DateIdeaModel.fromFirestore(doc)).toList());
  }

  Future<DateIdeaModel?> getRandomDateIdea() async {
    final snapshot = await _firestore.collection('date_ideas').get();
    final docs = snapshot.docs;
    if (docs.isEmpty) return null;
    docs.shuffle();
    return DateIdeaModel.fromFirestore(docs.first);
  }

  Future<void> addFavorite(String ideaId) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Not authenticated');
    await _firestore.collection('users').doc(user.uid).collection('favorite_date_ideas').doc(ideaId).set({'addedAt': FieldValue.serverTimestamp()});
  }

  Stream<List<String>> getFavorites() {
    final user = _auth.currentUser;
    if (user == null) {
      return Stream.value([]);
    }
    return _firestore.collection('users').doc(user.uid).collection('favorite_date_ideas').snapshots().map((snapshot) => snapshot.docs.map((doc) => doc.id).toList());
  }
} 