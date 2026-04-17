import 'package:uuid/uuid.dart';

class Task {
  final String id;

  String title;

  bool isDone;
  bool importance;
  bool urgency;

  String category;

  DateTime? dueDate;

  final DateTime createdAt;

  // 🔥 NOVO → essencial para relatórios
  DateTime? completedAt;

  // 🔥 NOVO → quantas vezes essa tarefa foi foco
  int focusCount;

  // 🔥 NOVO → total de tempo gasto (minutos)
  int totalFocusMinutes;

  Task({
    String? id,
    required this.title,
    this.isDone = false,
    this.importance = false,
    this.urgency = false,
    this.category = "Outros",
    this.dueDate,
    DateTime? createdAt,

    // novos
    this.completedAt,
    this.focusCount = 0,
    this.totalFocusMinutes = 0,
  }) : id = id ?? const Uuid().v4(),
       createdAt = createdAt ?? DateTime.now();

  // ================= PROFISSIONAL =================

  void markDone() {
    isDone = true;
    completedAt = DateTime.now();
  }

  void markUndone() {
    isDone = false;
    completedAt = null;
  }

  void addFocusSession(int minutes) {
    focusCount++;
    totalFocusMinutes += minutes;
  }
}
