import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task_model.dart';
import '../models/category_model.dart';
import '../providers/task_provider.dart';
import '../screens/task_detail_screen.dart';
import 'glass_container.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  const TaskCard({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TaskProvider>(context, listen: false);
    final category = provider.categories.firstWhere(
      (c) => c.id == task.categoryId,
      orElse: () => Category(id: 0, name: 'Personal', color: Colors.blue.toARGB32(), iconCode: 0xe491),
    );

    final subtasks = provider.getSubtasks(task.id!);
    final subtasksDone = subtasks.where((s) => s.isCompleted).length;
    final progress = subtasks.isEmpty ? (task.isCompleted ? 1.0 : 0.0) : subtasksDone / subtasks.length;

    return Dismissible(
      key: Key('task_${task.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => provider.deleteTask(task.id!),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.redAccent.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.redAccent),
      ),
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => TaskDetailScreen(task: task)),
        ),
        child: GlassContainer(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  // Status Checkbox
                  GestureDetector(
                    onTap: () => provider.toggleTask(task),
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: task.isCompleted 
                            ? Color(category.color) 
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: task.isCompleted 
                              ? Colors.transparent 
                              : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
                        ),
                      ),
                      child: task.isCompleted 
                          ? const Icon(Icons.check, size: 18, color: Colors.white) 
                          : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  
                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: task.isCompleted 
                                ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.38) 
                                : Theme.of(context).colorScheme.onSurface,
                            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(category.icon, size: 12, color: Color(category.color)),
                            const SizedBox(width: 4),
                            Text(
                              category.name,
                              style: TextStyle(fontSize: 12, color: Color(category.color)),
                            ),
                            const SizedBox(width: 12),
                            if (task.dueDate != null) ...[
                              Icon(Icons.calendar_today, size: 12, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.38)),
                              const SizedBox(width: 4),
                              Text(
                                _formatDueDate(task.dueDate),
                                style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.38)),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  // Priority
                  _PriorityBadge(priority: task.priority),
                ],
              ),
              
              // Progress Bar if subtasks exist
              if (subtasks.isNotEmpty) ...[
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: (Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black).withValues(alpha: 0.05),
                    valueColor: AlwaysStoppedAnimation<Color>(Color(category.color)),
                    minHeight: 4,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "$subtasksDone/${subtasks.length} Subtasks",
                      style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.38)),
                    ),
                    Text(
                      "${(progress * 100).toInt()}%",
                      style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.38)),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatDueDate(DateTime? date) {
    if (date == null) return '';
    final now = DateTime.now();
    if (date.day == now.day && date.month == now.month) return 'Today';
    if (date.day == now.day + 1 && date.month == now.month) return 'Tomorrow';
    return "${date.day}/${date.month}";
  }
}

class _PriorityBadge extends StatelessWidget {
  final String priority;
  const _PriorityBadge({required this.priority});

  @override
  Widget build(BuildContext context) {
    Color color = Colors.green;
    if (priority == 'High') color = Colors.redAccent;
    if (priority == 'Medium') color = Colors.orangeAccent;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        priority,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}
