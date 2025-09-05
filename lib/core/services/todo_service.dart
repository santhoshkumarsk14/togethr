import '../models/todo_model.dart';
import '../firebase_config.dart';

class TodoService {
  final _firestore = FirebaseConfig.firestore;

  Stream<List<TodoModel>> getTodos(String coupleId) {
    return _firestore
      .collection('todos')
      .where('coupleId', isEqualTo: coupleId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => TodoModel.fromFirestore(doc)).toList());
  }

  Future<void> addTodo(TodoModel todo) async {
    try {
      await _firestore.collection('todos').add(todo.toFirestore());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateTodo(String id, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('todos').doc(id).update(data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteTodo(String id) async {
    try {
      await _firestore.collection('todos').doc(id).delete();
    } catch (e) {
      rethrow;
    }
  }
} 