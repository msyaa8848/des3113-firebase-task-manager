import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AppFirebaseService {
  // Singleton instance
  static final AppFirebaseService _instance = AppFirebaseService._internal();
  factory AppFirebaseService() => _instance;
  AppFirebaseService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Authentication State
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  // Sign In
  Future<UserCredential> signIn(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // Sign Up / Register
  Future<UserCredential> signUp(String email, String password) async {
    return await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // Sign Out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Fetch stream of tasks for a specific user ordered by creation date
  Stream<QuerySnapshot> getTasksStream(String userId) {
    return _firestore
        .collection('tasks')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Add a new task (by default incomplete)
  Future<DocumentReference> addTask({
    required String title,
    required String description,
    required String userId,
    DateTime? dueDate,
  }) async {
    return await _firestore.collection('tasks').add({
      'title': title,
      'description': description,
      'userId': userId,
      'isCompleted': false,
      'createdAt': FieldValue.serverTimestamp(),
      'dueDate': dueDate != null ? Timestamp.fromDate(dueDate) : null,
    });
  }

  // Update an existing task
  Future<void> updateTask({
    required String docId,
    required String title,
    required String description,
    DateTime? dueDate,
  }) async {
    await _firestore.collection('tasks').doc(docId).update({
      'title': title,
      'description': description,
      'dueDate': dueDate != null ? Timestamp.fromDate(dueDate) : null,
    });
  }

  // Toggle/Update status of a task
  Future<void> toggleTaskStatus({
    required String docId,
    required bool isCompleted,
  }) async {
    await _firestore.collection('tasks').doc(docId).update({
      'isCompleted': isCompleted,
    });
  }

  // Delete a task
  Future<void> deleteTask(String docId) async {
    await _firestore.collection('tasks').doc(docId).delete();
  }
}
