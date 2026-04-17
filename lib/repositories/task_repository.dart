import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_ui_class/models/card_data_model.dart';

class TaskStreamData {
  final List<CardDataModel> tasks;
  final bool hasPendingWrites;
  final bool isFromCache;

  const TaskStreamData({
    required this.tasks,
    required this.hasPendingWrites,
    required this.isFromCache,
  });
}

class TaskRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionName = 'tasks';

  /// Add a new task to Firestore
  /// Returns the ID of the newly created task
  Future<String> addTask(CardDataModel task) async {
    try {
      //Add task to Firestore and get the document reference
      DocumentReference docRef = await _firestore
          .collection(_collectionName)
          .add(task.toJson());

      // Wait until Firestore confirms this write from the server.
      await docRef
          .snapshots(includeMetadataChanges: true)
          .firstWhere(
            (snapshot) =>
                snapshot.exists &&
                !snapshot.metadata.hasPendingWrites &&
                !snapshot.metadata.isFromCache,
          )
          .timeout(
            const Duration(seconds: 20),
            onTimeout:
                () =>
                    throw TimeoutException(
                      'Task was saved locally but did not sync to Firestore server yet.',
                    ),
          );

      print('Task added successfully with ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('Error adding task: $e');
      throw Exception('Failed to add task: $e');
    }
  }

  /// Delete a task from Firestore using its ID
  Future<void> deleteTask(String taskId) async {
    try {
      await _firestore.collection(_collectionName).doc(taskId).delete();
      print('Task deleted successfully with ID: $taskId');
    } catch (e) {
      print('Error deleting task: $e');
      throw Exception('Failed to delete task: $e');
    }
  }

  /// Get all tasks as a Stream for real-time updates
  Stream<TaskStreamData> getTasksStream() {
    return _firestore
        .collection(_collectionName)
        .orderBy('createdAt', descending: true)
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) {
          final tasks =
              snapshot.docs.where((doc) => !doc.metadata.hasPendingWrites).map((
                doc,
              ) {
                return CardDataModel.fromJson(doc.data(), doc.id);
              }).toList();

          final hasPendingWrites =
              snapshot.docs
                  .where((doc) => doc.metadata.hasPendingWrites)
                  .isNotEmpty;

          return TaskStreamData(
            tasks: tasks,
            hasPendingWrites: hasPendingWrites,
            isFromCache: snapshot.metadata.isFromCache,
          );
        })
        .handleError((error) {
          print('Error in getTasksStream: $error');
          return const TaskStreamData(
            tasks: [],
            hasPendingWrites: false,
            isFromCache: true,
          );
        });
  }

  /// Get a single task by ID
  Future<CardDataModel?> getTaskById(String taskId) async {
    try {
      DocumentSnapshot doc =
          await _firestore.collection(_collectionName).doc(taskId).get();
      if (doc.exists) {
        return CardDataModel.fromJson(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }
      return null;
    } catch (e) {
      print('Error getting task: $e');
      throw Exception('Failed to get task: $e');
    }
  }

  /// Update an existing task
  Future<void> updateTask(String taskId, CardDataModel task) async {
    try {
      await _firestore
          .collection(_collectionName)
          .doc(taskId)
          .update(task.toJson());
      print('Task updated successfully with ID: $taskId');
    } catch (e) {
      print('Error updating task: $e');
      throw Exception('Failed to update task: $e');
    }
  }
}
