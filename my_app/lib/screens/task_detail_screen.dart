import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task_model.dart';
import '../models/subtask_model.dart';
import '../providers/task_provider.dart';
import '../widgets/glass_container.dart';

class TaskDetailScreen extends StatefulWidget {
  final Task task;
  const TaskDetailScreen({super.key, required this.task});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late TextEditingController _titleController;
  late TextEditingController _notesController;
  late TextEditingController _subtaskController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.title);
    _notesController = TextEditingController(text: widget.task.notes);
    _subtaskController = TextEditingController();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TaskProvider>(context);
    final subtasks = provider.getSubtasks(widget.task.id!);

    return Scaffold(
      body: Stack(
        children: [
          // Header Background
          Container(
            height: 250,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF6366F1), Color(0xFF090D1A)],
              ),
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                // Top Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Text('Task Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                        onPressed: () {
                          provider.deleteTask(widget.task.id!);
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                ),
                
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title Input
                        TextField(
                          controller: _titleController,
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
                          decoration: const InputDecoration(border: InputBorder.none, hintText: 'Task Title'),
                          onChanged: (v) => provider.updateTask(widget.task.copyWith(title: v)),
                        ),
                        const SizedBox(height: 24),
                        
                        // Task Info
                        GlassContainer(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              _InfoTile(
                                icon: Icons.calendar_today_rounded,
                                title: 'Due Date',
                                value: widget.task.dueDate != null 
                                    ? "${widget.task.dueDate!.day}/${widget.task.dueDate!.month}/${widget.task.dueDate!.year}"
                                    : 'No date set',
                                color: Colors.blueAccent,
                                onTap: () async {
                                  final picked = await showDatePicker(
                                    context: context,
                                    initialDate: widget.task.dueDate ?? DateTime.now(),
                                    firstDate: DateTime.now(),
                                    lastDate: DateTime.now().add(const Duration(days: 365)),
                                  );
                                  if (picked != null) provider.updateTask(widget.task.copyWith(dueDate: picked));
                                },
                              ),
                              const Divider(color: Colors.white10, height: 32),
                              _InfoTile(
                                icon: Icons.priority_high_rounded,
                                title: 'Priority',
                                value: widget.task.priority,
                                color: widget.task.priority == 'High' ? Colors.redAccent : Colors.orangeAccent,
                                onTap: () => _showPriorityDialog(context, provider),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        
                        // Subtasks
                        Text('SUBTASKS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.38), letterSpacing: 1.5)),
                        const SizedBox(height: 16),
                        ...subtasks.map((s) => _SubtaskTile(subtask: s, provider: provider)),
                        
                        // Add Subtask Input
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: TextField(
                            controller: _subtaskController,
                            decoration: InputDecoration(
                              hintText: 'Add a subtask...',
                              prefixIcon: const Icon(Icons.add, color: Color(0xFF6366F1)),
                              border: InputBorder.none,
                            ),
                            onSubmitted: (v) {
                              if (v.isNotEmpty) {
                                provider.addSubtask(Subtask(taskId: widget.task.id!, title: v));
                                _subtaskController.clear();
                              }
                            },
                          ),
                        ),
                        const SizedBox(height: 32),
                        
                        // Notes
                        Text('NOTES', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.38), letterSpacing: 1.5)),
                        const SizedBox(height: 16),
                        GlassContainer(
                          padding: const EdgeInsets.all(16),
                          child: TextField(
                            controller: _notesController,
                            maxLines: 5,
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                            decoration: const InputDecoration(hintText: 'Add some notes...', border: InputBorder.none),
                            onChanged: (v) => provider.updateTask(widget.task.copyWith(notes: v)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showPriorityDialog(BuildContext context, TaskProvider provider) {
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Set Priority'),
        children: ['High', 'Medium', 'Low'].map((p) => SimpleDialogOption(
          onPressed: () {
            provider.updateTask(widget.task.copyWith(priority: p));
            Navigator.pop(context);
          },
          child: Text(p),
        )).toList(),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;
  final VoidCallback onTap;

  const _InfoTile({required this.icon, required this.title, required this.value, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.38))),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
            ]),
          ),
          Icon(Icons.chevron_right_rounded, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.24)),
        ],
      ),
    );
  }
}

class _SubtaskTile extends StatelessWidget {
  final Subtask subtask;
  final TaskProvider provider;
  const _SubtaskTile({required this.subtask, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Checkbox(
            value: subtask.isCompleted,
            activeColor: const Color(0xFF6366F1),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            onChanged: (_) => provider.toggleSubtask(subtask),
          ),
          Expanded(
            child: Text(
              subtask.title,
              style: TextStyle(
                decoration: subtask.isCompleted ? TextDecoration.lineThrough : null,
                color: subtask.isCompleted 
                    ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.38) 
                    : Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
