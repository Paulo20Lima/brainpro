import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../models/focus_session_model.dart';
import '../database/database_helper.dart';
import '../services/notification_service.dart';

class BrainProProvider with ChangeNotifier {
  final _db = DatabaseHelper.instance;
  final _notif = NotificationService.instance;

  final List<Task> _tasks = [];
  final List<FocusSession> _sessions = [];

  int _streak = 0;
  DateTime? _lastActiveDay;
  int _dailyGoalMinutes = 60;
  int _pomodoroCount = 0;

  // ================= INIT =================

  Future<void> init() async {
    await _db.init();

    try {
      await _notif.init();
    } catch (_) {}

    _tasks.addAll(await _db.getAllTasks());
    _sessions.addAll(await _db.getAllSessions());

    final streak = await _db.getSetting('streak');
    if (streak != null) _streak = int.parse(streak);

    final lastDay = await _db.getSetting('lastActiveDay');
    if (lastDay != null) _lastActiveDay = DateTime.parse(lastDay);

    final goal = await _db.getSetting('dailyGoalMinutes');
    if (goal != null) _dailyGoalMinutes = int.parse(goal);

    final pomodoro = await _db.getSetting('pomodoroCount');
    if (pomodoro != null) _pomodoroCount = int.parse(pomodoro);

    try {
      await _notif.checkTodayTasks(_tasks);
    } catch (_) {}

    notifyListeners();
  }

  // ================= GETTERS =================

  List<Task> get tasks => _tasks;
  List<Task> get pendingTasks => _tasks.where((t) => !t.isDone).toList();
  List<Task> get completedTasks => _tasks.where((t) => t.isDone).toList();
  List<FocusSession> get sessions => _sessions;

  int get streak => _streak;
  int get dailyGoalMinutes => _dailyGoalMinutes;
  int get pomodoroCount => _pomodoroCount;
  bool get isLongBreak => _pomodoroCount % 4 == 0 && _pomodoroCount != 0;

  // ================= ID SEGURO NOTIFICAÇÃO =================

  int _safeNotifId(String id) => id.hashCode.abs() % 2147483647;

  // ================= TASK =================

  Future<void> addTask(
    String title,
    bool imp,
    bool urg,
    String category,
    DateTime? dueDate,
  ) async {
    final task = Task(
      title: title,
      importance: imp,
      urgency: urg,
      category: category,
      dueDate: dueDate,
    );
    await _db.insertTask(task);
    _tasks.add(task);
    try {
      if (_notif.isDueToday(dueDate)) await _notif.notifyTaskDueToday(task);
    } catch (_) {}
    notifyListeners();
  }

  Future<void> updateTask(
    String id,
    String title,
    bool imp,
    bool urg,
    String category,
    DateTime? dueDate,
  ) async {
    final t = _tasks.firstWhere((e) => e.id == id);
    t.title = title;
    t.importance = imp;
    t.urgency = urg;
    t.category = category;
    t.dueDate = dueDate;
    await _db.updateTask(t);
    try {
      if (_notif.isDueToday(dueDate)) await _notif.notifyTaskDueToday(t);
    } catch (_) {}
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    await _db.deleteTask(id);
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
    try {
      await _notif.cancel(_safeNotifId(id));
      await _notif.cancel(_safeNotifId(id) + 1);
    } catch (_) {}
  }

  Future<void> toggleDone(String id) async {
    final t = _tasks.firstWhere((e) => e.id == id);
    if (t.isDone) {
      t.markUndone();
    } else {
      t.markDone();
    }
    await _db.updateTask(t);
    notifyListeners();
    try {
      if (t.isDone) {
        await _notif.cancel(_safeNotifId(id));
        await _notif.cancel(_safeNotifId(id) + 1);
      }
    } catch (_) {}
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

  Future<void> setDailyGoal(int minutes) async {
    _dailyGoalMinutes = minutes;
    await _db.setSetting('dailyGoalMinutes', minutes.toString());
    notifyListeners();
  }

  double get goalProgress {
    if (_dailyGoalMinutes == 0) return 0;
    return (todayFocusMinutes / _dailyGoalMinutes).clamp(0.0, 1.0);
  }

  // ================= POMODORO =================

  Future<void> completePomodoro() async {
    _pomodoroCount++;
    await _db.setSetting('pomodoroCount', _pomodoroCount.toString());
    notifyListeners();
  }

  // ================= FOCO =================

  Future<void> addSession(FocusSession session) async {
    await _db.insertSession(session);
    _sessions.add(session);
    final task = _tasks.firstWhere(
      (t) => t.id == session.taskId,
      orElse: () => throw Exception("Task não encontrada"),
    );
    task.addFocusSession(session.durationMinutes);
    await _db.updateTask(task);
    await _updateStreak(session.startTime);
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

  // ================= STREAK =================

  Future<void> _updateStreak(DateTime date) async {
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
      } else if (diff == 1) {
        _streak++;
      } else {
        _streak = 1;
      }
    }
    _lastActiveDay = today;
    await _db.setSetting('streak', _streak.toString());
    await _db.setSetting('lastActiveDay', today.toIso8601String());
  }

  // ================= RECOMEÇAR DIA =================

  /// Zera o progresso do dia (sessões de hoje + tarefas concluídas hoje),
  /// mas mantém histórico de outros dias intacto.
  Future<void> resetDay() async {
    final today = DateTime.now();

    // Remove sessões de hoje da lista em memória (mantém histórico no DB)
    _sessions.removeWhere(
      (s) =>
          s.date.year == today.year &&
          s.date.month == today.month &&
          s.date.day == today.day,
    );

    // Desmarca tarefas concluídas hoje
    for (final t in _tasks) {
      if (t.isDone &&
          t.completedAt != null &&
          t.completedAt!.year == today.year &&
          t.completedAt!.month == today.month &&
          t.completedAt!.day == today.day) {
        t.markUndone();
        await _db.updateTask(t);
      }
    }

    notifyListeners();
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

  // ================= INSIGHTS =================

  Task? getMostCompletedTask() {
    if (_tasks.isEmpty) return null;
    final sorted = List<Task>.from(_tasks)
      ..sort((a, b) => b.focusCount.compareTo(a.focusCount));
    return sorted.first.focusCount == 0 ? null : sorted.first;
  }

  Task? getMostProcrastinatedTask() {
    final now = DateTime.now();
    final lateTasks =
        _tasks
            .where(
              (t) => !t.isDone && t.dueDate != null && t.dueDate!.isBefore(now),
            )
            .toList();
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