import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class TaskService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Add a new task
  Future<String?> addTask({
    required String title,
    required String description,
    required DateTime dueDate,
    required String userId,
  }) async {
    try {
      final docRef = await _firestore.collection('tasks').add({
        'title': title.trim(),
        'description': description.trim(),
        'dueDate': Timestamp.fromDate(dueDate),
        'userId': userId,
        'createdAt': FieldValue.serverTimestamp(),
        'isCompleted': false,
      });

      return docRef.id;
    } catch (e, stackTrace) {
      debugPrint('Add task error: $e');
      debugPrintStack(stackTrace: stackTrace);
      return null;
    }
  }

  /// Get all tasks for a user (real-time)
  Stream<QuerySnapshot<Map<String, dynamic>>> getUserTasks(String userId) {
    return _firestore
        .collection('tasks')
        .where('userId', isEqualTo: userId)
        .orderBy('dueDate', descending: false)
        .snapshots();
  }
}
