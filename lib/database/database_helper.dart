import 'package:hive_flutter/hive_flutter.dart';
import '../models/task_model.dart';
import '../models/focus_session_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  DatabaseHelper._init();

  static const _tasksBox = 'tasks';
  static const _sessionsBox = 'sessions';
  static const _settingsBox = 'settings';

  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_tasksBox);
    await Hive.openBox(_sessionsBox);
    await Hive.openBox<String>(_settingsBox);
  }

  // ================= TASKS =================

  Future<void> insertTask(Task task) async {
    final box = Hive.box(_tasksBox);
    await box.put(task.id, _taskToMap(task));
  }

  Future<void> updateTask(Task task) async {
    final box = Hive.box(_tasksBox);
    await box.put(task.id, _taskToMap(task));
  }

  Future<void> deleteTask(String id) async {
    final box = Hive.box(_tasksBox);
    await box.delete(id);
  }

  Future<List<Task>> getAllTasks() async {
    final box = Hive.box(_tasksBox);
    return box.values
        .map((e) => _taskFromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Map<String, dynamic> _taskToMap(Task t) => {
    'id': t.id,
    'title': t.title,
    'isDone': t.isDone,
    'importance': t.importance,
    'urgency': t.urgency,
    'category': t.category,
    'dueDate': t.dueDate?.toIso8601String(),
    'createdAt': t.createdAt.toIso8601String(),
    'completedAt': t.completedAt?.toIso8601String(),
    'focusCount': t.focusCount,
    'totalFocusMinutes': t.totalFocusMinutes,
  };

  Task _taskFromMap(Map<String, dynamic> m) => Task(
    id: m['id'] as String,
    title: m['title'] as String,
    isDone: m['isDone'] as bool,
    importance: m['importance'] as bool,
    urgency: m['urgency'] as bool,
    category: m['category'] as String,
    dueDate:
        m['dueDate'] != null ? DateTime.parse(m['dueDate'] as String) : null,
    createdAt: DateTime.parse(m['createdAt'] as String),
    completedAt:
        m['completedAt'] != null
            ? DateTime.parse(m['completedAt'] as String)
            : null,
    focusCount: m['focusCount'] as int,
    totalFocusMinutes: m['totalFocusMinutes'] as int,
  );

  // ================= SESSIONS =================

  Future<void> insertSession(FocusSession session) async {
    final box = Hive.box(_sessionsBox);
    await box.put(session.id, {
      'id': session.id,
      'taskId': session.taskId,
      'startTime': session.startTime.toIso8601String(),
      'endTime': session.endTime.toIso8601String(),
    });
  }

  Future<List<FocusSession>> getAllSessions() async {
    final box = Hive.box(_sessionsBox);
    return box.values.map((e) {
      final m = Map<String, dynamic>.from(e as Map);
      return FocusSession(
        id: m['id'] as String,
        taskId: m['taskId'] as String,
        startTime: DateTime.parse(m['startTime'] as String),
        endTime: DateTime.parse(m['endTime'] as String),
      );
    }).toList();
  }

  // ================= SETTINGS =================

  Future<void> setSetting(String key, String value) async {
    final box = Hive.box<String>(_settingsBox);
    await box.put(key, value);
  }

  Future<String?> getSetting(String key) async {
    final box = Hive.box<String>(_settingsBox);
    return box.get(key);
  }
}
