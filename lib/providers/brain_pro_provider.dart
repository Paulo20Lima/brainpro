import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../models/focus_session_model.dart';

class BrainProProvider with ChangeNotifier {
  final List<Task> _tasks = [];
  final List<FocusSession> _sessions = [];

  // ================= STREAK =================
  int _streak = 0;
  DateTime? _lastActiveDay;

  // ================= META =================
  int _dailyGoalMinutes = 60;

  // ================= POMODORO =================
  int _pomodoroCount = 0;

  // ================= GETTERS =================

  List<Task> get tasks => _tasks;

  List<Task> get pendingTasks => _tasks.where((t) => !t.isDone).toList();

  List<Task> get completedTasks => _tasks.where((t) => t.isDone).toList();

  int get streak => _streak;
  int get dailyGoalMinutes => _dailyGoalMinutes;
  int get pomodoroCount => _pomodoroCount;

  bool get isLongBreak => _pomodoroCount % 4 == 0 && _pomodoroCount != 0;

  // ================= TASK =================

  void addTask(
    String title,
    bool imp,
    bool urg,
    String category,
    DateTime? dueDate,
  ) {
    _tasks.add(
      Task(
        title: title,
        importance: imp,
        urgency: urg,
        category: category,
        dueDate: dueDate,
      ),
    );
    notifyListeners();
  }

  void updateTask(
    String id,
    String title,
    bool imp,
    bool urg,
    String category,
    DateTime? dueDate,
  ) {
    final t = _tasks.firstWhere((e) => e.id == id);
    t.title = title;
    t.importance = imp;
    t.urgency = urg;
    t.category = category;
    t.dueDate = dueDate;
    notifyListeners();
  }

  void deleteTask(String id) {
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  // 🔥 CORRIGIDO (ESSENCIAL)
  void toggleDone(String id) {
    final t = _tasks.firstWhere((e) => e.id == id);

    if (t.isDone) {
      t.markUndone();
    } else {
      t.markDone(); // agora salva completedAt
    }

    notifyListeners();
  }

  // ================= AUTO TASK =================

  Task? getAutoTask() {
    if (pendingTasks.isEmpty) return null;

    final critical =
        pendingTasks.where((t) => t.importance && t.urgency).toList();
    if (critical.isNotEmpty) return critical.first;

    final important = pendingTasks.where((t) => t.importance).toList();
    if (important.isNotEmpty) return null;

    return pendingTasks.first;
  }

  // ================= META =================

  void setDailyGoal(int minutes) {
    _dailyGoalMinutes = minutes;
    notifyListeners();
  }

  double get goalProgress {
    if (_dailyGoalMinutes == 0) return 0;
    return (todayFocusMinutes / _dailyGoalMinutes).clamp(0.0, 1.0);
  }

  // ================= POMODORO =================

  void completePomodoro() {
    _pomodoroCount++;
    notifyListeners();
  }

  // ================= FOCO =================

  void addSession(FocusSession session) {
    _sessions.add(session);

    // 🔥 atualiza tarefa com dados reais
    final task = _tasks.firstWhere(
      (t) => t.id == session.taskId,
      orElse: () => throw Exception("Task não encontrada"),
    );

    task.addFocusSession(session.durationMinutes);

    _updateStreak(session.startTime);

    notifyListeners();
  }

  int get todayFocusMinutes {
    final today = DateTime.now();

    return _sessions
        .where(
          (s) =>
              s.date.year == today.year &&
              s.date.month == today.month &&
              s.date.day == today.day,
        )
        .fold(0, (sum, s) => sum + s.durationMinutes);
  }

  // ================= STREAK REAL =================

  void _updateStreak(DateTime date) {
    final today = DateTime(date.year, date.month, date.day);

    if (_lastActiveDay == null) {
      _streak = 1;
    } else {
      final last = DateTime(
        _lastActiveDay!.year,
        _lastActiveDay!.month,
        _lastActiveDay!.day,
      );

      final diff = today.difference(last).inDays;

      if (diff == 0) {
        // mesmo dia → mantém
      } else if (diff == 1) {
        _streak++;
      } else {
        _streak = 1;
      }
    }

    _lastActiveDay = today;
  }

  // ================= TAREFAS HOJE =================

  List<Task> getTodayCompletedTasks() {
    final today = DateTime.now();

    return _tasks.where((t) {
      if (!t.isDone || t.completedAt == null) return false;

      final d = t.completedAt!;
      return d.year == today.year &&
          d.month == today.month &&
          d.day == today.day;
    }).toList();
  }

  // ================= INSIGHTS REAIS =================

  // 🔥 mais usada (baseado em foco real)
  Task? getMostCompletedTask() {
    if (_tasks.isEmpty) return null;

    final sorted = List<Task>.from(_tasks)
      ..sort((a, b) => b.focusCount.compareTo(a.focusCount));

    return sorted.first.focusCount == 0 ? null : sorted.first;
  }

  // ⚠️ mais procrastinada
  Task? getMostProcrastinatedTask() {
    final now = DateTime.now();

    final lateTasks =
        _tasks.where((t) {
          return !t.isDone && t.dueDate != null && t.dueDate!.isBefore(now);
        }).toList();

    if (lateTasks.isEmpty) return null;

    lateTasks.sort((a, b) => a.dueDate!.compareTo(b.dueDate!));

    return lateTasks.first;
  }

  // ================= RELATÓRIOS =================

  List<Task> get upcomingTasks {
    final now = DateTime.now();

    final future =
        _tasks
            .where((t) => t.dueDate != null && t.dueDate!.isAfter(now))
            .toList();

    future.sort((a, b) => a.dueDate!.compareTo(b.dueDate!));
    return future;
  }

  Map<String, int> getLast7DaysFocus() {
    final Map<String, int> data = {};

    for (int i = 6; i >= 0; i--) {
      final day = DateTime.now().subtract(Duration(days: i));

      final total = _sessions
          .where(
            (s) =>
                s.date.year == day.year &&
                s.date.month == day.month &&
                s.date.day == day.day,
          )
          .fold(0, (sum, s) => sum + s.durationMinutes);

      data["${day.day}/${day.month}"] = total;
    }

    return data;
  }
}
