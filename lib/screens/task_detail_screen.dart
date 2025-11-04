import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:to_do_app/data/database.dart';

class TaskDetailScreen extends StatefulWidget {
  final ToDoTask task;

  const TaskDetailScreen({
    super.key,
    required this.task,
  });

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  final ToDoDataBase _db = ToDoDataBase();
  final _myBox = Hive.box('tasks');
  late ToDoTask _currentTask;
  bool _isEditing = false;
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _currentTask = widget.task;
    _titleController.text = _currentTask.title;
    _descriptionController.text = _currentTask.description;
    _db.loadData();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _updateCurrentTask() {
    _db.loadData();
    final updatedTask = _db.toDoList.firstWhere(
      (task) => task.id == _currentTask.id,
      orElse: () => _currentTask,
    );
    setState(() {
      _currentTask = updatedTask;
      if (!_isEditing) {
        _titleController.text = _currentTask.title;
        _descriptionController.text = _currentTask.description;
      }
    });
  }

  void _toggleCompletion() {
    _db.toggleTaskCompletion(_currentTask.id);
    _updateCurrentTask();
  }

  void _startEditing() {
    setState(() {
      _isEditing = true;
    });
  }

  void _cancelEditing() {
    setState(() {
      _isEditing = false;
      _db.loadData();
      final updatedTask = _db.toDoList.firstWhere(
        (task) => task.id == _currentTask.id,
        orElse: () => _currentTask,
      );
      _currentTask = updatedTask;
      _titleController.text = _currentTask.title;
      _descriptionController.text = _currentTask.description;
    });
  }

  void _saveChanges() {
    if (_formKey.currentState!.validate()) {
      _currentTask.title = _titleController.text.trim();
      _currentTask.description = _descriptionController.text.trim();
      _db.updateTask(_currentTask);
      setState(() {
        _isEditing = false;
      });
      _updateCurrentTask();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Task updated successfully'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _deleteTask() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _db.deleteTask(_currentTask.id);
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _myBox.listenable(),
      builder: (context, box, widget) {
        _db.loadData();
        final updatedTask = _db.toDoList.firstWhere(
          (task) => task.id == _currentTask.id,
          orElse: () => _currentTask,
        );
        
        if (updatedTask.title != _currentTask.title ||
            updatedTask.description != _currentTask.description ||
            updatedTask.isCompleted != _currentTask.isCompleted) {
          _currentTask = updatedTask;
          if (!_isEditing) {
            _titleController.text = _currentTask.title;
            _descriptionController.text = _currentTask.description;
          }
        }
        
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: const Text('Task Details'),
            backgroundColor: Colors.transparent,
            elevation: 0,
            actions: [
              if (!_isEditing) ...[
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: _startEditing,
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: _deleteTask,
                ),
              ],
            ],
          ),
          body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: _currentTask.isCompleted
                        ? Colors.green.withValues(alpha: 0.1)
                        : Colors.purple.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _currentTask.isCompleted
                          ? Colors.green.withValues(alpha: 0.3)
                          : Colors.purple.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: _currentTask.isCompleted
                              ? Colors.green
                              : Colors.purple,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _currentTask.isCompleted
                              ? Icons.check
                              : Icons.schedule,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _currentTask.isCompleted
                                  ? 'Completed'
                                  : 'In Progress',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: _currentTask.isCompleted
                                    ? Colors.green
                                    : Colors.purple,
                              ),
                            ),
                            Text(
                              _currentTask.isCompleted
                                  ? 'This task has been completed'
                                  : 'This task is in progress',
                              style: TextStyle(
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Title
                TextFormField(
                  controller: _titleController,
                  enabled: _isEditing,
                  decoration: InputDecoration(
                    labelText: 'Task Title',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: Colors.purple, width: 2),
                    ),
                    filled: true,
                    fillColor: _isEditing ? Colors.white : Colors.grey[50],
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter task title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Description
                TextFormField(
                  controller: _descriptionController,
                  enabled: _isEditing,
                  decoration: InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: Colors.purple, width: 2),
                    ),
                    filled: true,
                    fillColor: _isEditing ? Colors.white : Colors.grey[50],
                  ),
                  maxLines: 4,
                ),
                const SizedBox(height: 20),

                // Dates
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.access_time,
                              color: Colors.grey[600], size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Created: ${_formatDate(_currentTask.createdAt)}',
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                      if (_currentTask.isCompleted &&
                          _currentTask.completedAt != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.check_circle,
                                color: Colors.green[600], size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Completed: ${_formatDate(_currentTask.completedAt!)}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 32),
                if (_isEditing) ...[
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _cancelEditing,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            side: BorderSide(color: Colors.grey[300]!),
                          ),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _saveChanges,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: const Text('Save Changes'),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _toggleCompletion,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _currentTask.isCompleted
                            ? Colors.orange[600]
                            : Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        _currentTask.isCompleted
                            ? 'Mark as Incomplete'
                            : 'Mark as Complete',
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
