import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';
import '../screens/task_form_screen.dart';

class TaskCard extends ConsumerWidget {
  final Task task;

  const TaskCard({super.key, required this.task});

  Color _getStatusColor(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return Colors.orange;
      case TaskStatus.inProgress:
        return Colors.blue;
      case TaskStatus.done:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(taskProvider);

    final blockedTask = tasks.firstWhere(
      (t) => t.id == task.blockedByTaskId,
      orElse: () => Task(
        id: '',
        title: '',
        description: '',
        dueDate: DateTime.now(),
        status: TaskStatus.done,
      ),
    );

    final isBlocked =
        task.blockedByTaskId != null &&
        blockedTask.status != TaskStatus.done;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isBlocked ? Colors.grey[200] : Colors.white,
        borderRadius: BorderRadius.circular(18), // ✅ smoother corners
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05), // ✅ softer shadow
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),

        // ✅ Improved Title
        title: Text(
          task.title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),

        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 6),

            // ✅ Improved Description
            Text(
              task.description,
              style: const TextStyle(
                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              "Due: ${task.dueDate.toLocal().toString().split(' ')[0]}",
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),

        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 🎯 Status Badge (unchanged but already good)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color:
                    _getStatusColor(task.status).withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                task.status.name.toUpperCase(), // ✅ better visibility
                style: TextStyle(
                  color: _getStatusColor(task.status),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),

            const SizedBox(height: 8),

            PopupMenuButton(
              icon: const Icon(Icons.more_vert),
              onSelected: (value) {
                if (value == 'edit') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TaskFormScreen(task: task),
                    ),
                  );
                } else if (value == 'delete') {
                  ref
                      .read(taskProvider.notifier)
                      .deleteTask(task.id);
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}