import 'package:hive_flutter/hive_flutter.dart';

class ToDoTask {
  String id;
  String title;
  String description;
  bool isCompleted;
  DateTime createdAt;
  DateTime? completedAt;

  ToDoTask({
    required this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
    required this.createdAt,
    this.completedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  factory ToDoTask.fromMap(Map<String, dynamic> map) {
    return ToDoTask(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      isCompleted: map['isCompleted'] ?? false,
      createdAt: DateTime.parse(map['createdAt']),
      completedAt: map['completedAt'] != null
          ? DateTime.parse(map['completedAt'])
          : null,
    );
  }
}

class ToDoDataBase {
  List<ToDoTask> toDoList = [];
  final _myBox = Hive.box('tasks');

  void createInitialData() {
    toDoList = [
      ToDoTask(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: 'Welcome to To Do App',
        description:
            'This is your first task. You can edit or delete it anytime.',
        createdAt: DateTime.now(),
      ),
    ];
    updateDataBase();
  }

  void loadData() {
    final List<dynamic> data = _myBox.get('TODOLIST', defaultValue: []);

    // Handle migration from old format to new format
    if (data.isNotEmpty) {
      // Check if it's the old format (List of Lists)
      if (data.first is List) {
        // Convert old format to new format
        toDoList = data.map((item) {
          final List<dynamic> oldItem = item as List<dynamic>;
          return ToDoTask(
            id: DateTime.now().millisecondsSinceEpoch.toString() +
                oldItem[0].toString(),
            title: oldItem[0].toString(),
            description: 'Migrated from old format',
            isCompleted: oldItem[1] as bool,
            createdAt: DateTime.now(),
            completedAt: oldItem[1] as bool ? DateTime.now() : null,
          );
        }).toList();
        // Save in new format
        updateDataBase();
      } else {
        // New format (List of Maps)
        toDoList = data
            .map((item) => ToDoTask.fromMap(Map<String, dynamic>.from(item)))
            .toList();
      }
    } else {
      toDoList = [];
    }
  }

  void updateDataBase() {
    final List<Map<String, dynamic>> data =
        toDoList.map((task) => task.toMap()).toList();
    _myBox.put('TODOLIST', data);
  }

  void addTask(ToDoTask task) {
    toDoList.add(task);
    updateDataBase();
  }

  void updateTask(ToDoTask task) {
    final index = toDoList.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      toDoList[index] = task;
      updateDataBase();
    }
  }

  void deleteTask(String taskId) {
    toDoList.removeWhere((task) => task.id == taskId);
    updateDataBase();
  }

  void toggleTaskCompletion(String taskId) {
    final index = toDoList.indexWhere((task) => task.id == taskId);
    if (index != -1) {
      toDoList[index].isCompleted = !toDoList[index].isCompleted;
      toDoList[index].completedAt =
          toDoList[index].isCompleted ? DateTime.now() : null;
      updateDataBase();
    }
  }
}
