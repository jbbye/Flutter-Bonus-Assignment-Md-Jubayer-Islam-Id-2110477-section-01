import 'package:flutter/material.dart';
import 'package:flutter_ui_class/models/card_data_model.dart';
import 'package:flutter_ui_class/providers/task_management_provider.dart';
import 'package:flutter_ui_class/repositories/task_repository.dart';
import 'package:flutter_ui_class/screens/add_task_page.dart';
import 'package:flutter_ui_class/widgets/task_card_widget.dart';
import 'package:provider/provider.dart';

class UiPage extends StatefulWidget {
  const UiPage({super.key});

  @override
  State<UiPage> createState() => _UiPageState();
}

class _UiPageState extends State<UiPage> {
  String? _deletingTaskId;

  @override
  Widget build(BuildContext context) {
    print("Building UI Page...");

    final taskProvider = Provider.of<TaskManagementProvider>(
      context,
      listen: false,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text("Tasks"),
        backgroundColor: Colors.purpleAccent,
      ),
      body: StreamBuilder<TaskStreamData>(
        stream: taskProvider.getTasksStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              snapshot.data == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            print("StreamBuilder Error: ${snapshot.error}");
            // Fallback to local tasks if Firestore fails
            return _buildTaskList(taskProvider.tasks, taskProvider);
          }

          final streamData = snapshot.data;
          final tasks = streamData?.tasks ?? [];

          if (tasks.isEmpty) {
            return Column(
              children: [
                _buildSyncStatusBanner(streamData),
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inbox, size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          'No tasks yet',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tap the + button to create your first task',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }

          return Column(
            children: [
              _buildSyncStatusBanner(streamData),
              Expanded(child: _buildTaskList(tasks, taskProvider)),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (context) => const AddTaskPage()));
        },
        child: const Icon(Icons.add),
        backgroundColor: Colors.purpleAccent,
      ),
    );
  }

  Widget _buildSyncStatusBanner(TaskStreamData? streamData) {
    if (streamData == null) {
      return const SizedBox.shrink();
    }

    String message;
    Color background;
    Color foreground;

    if (streamData.hasPendingWrites) {
      message = 'Syncing changes to Firestore...';
      background = Colors.orange.shade100;
      foreground = Colors.orange.shade900;
    } else if (streamData.isFromCache) {
      message = 'Showing cached data (offline).';
      background = Colors.amber.shade100;
      foreground = Colors.brown.shade800;
    } else {
      message = 'Synced with Firestore server.';
      background = Colors.green.shade100;
      foreground = Colors.green.shade900;
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        message,
        style: TextStyle(color: foreground, fontWeight: FontWeight.w600),
      ),
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    String taskId,
    TaskManagementProvider taskProvider,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Task'),
          content: const Text('Are you sure you want to delete this task?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteTask(taskId, taskProvider);
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteTask(
    String taskId,
    TaskManagementProvider taskProvider,
  ) async {
    try {
      setState(() {
        _deletingTaskId = taskId;
      });

      await taskProvider.deleteTask(taskId);

      if (mounted) {
        setState(() {
          _deletingTaskId = null;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Task deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _deletingTaskId = null;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting task: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildTaskList(
    List<CardDataModel> tasks,
    TaskManagementProvider taskProvider,
  ) {
    return RefreshIndicator(
      onRefresh: () async {
        setState(() {});
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          final task = tasks[index];
          final isDeleting = _deletingTaskId == task.id;

          return TaskCardWidget(
            title: task.title,
            subtitle: task.subtitle,
            icon: Icons.task,
            isLoading: isDeleting,
            onDelete:
                task.id != null
                    ? () {
                      _showDeleteConfirmation(context, task.id!, taskProvider);
                    }
                    : null,
          );
        },
      ),
    );
  }
}
