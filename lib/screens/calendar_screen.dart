import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/brain_pro_provider.dart';
import '../models/task_model.dart';
import '../models/focus_session_model.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  // ================= NAVEGAÇÃO DE MÊS =================

  void _prevMonth() => setState(() {
    _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1);
  });

  void _nextMonth() => setState(() {
    _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1);
  });

  // ================= HELPERS =================

  /// Minutos focados em um dia específico
  int _focusMinutesFor(DateTime day, List<FocusSession> sessions) {
    return sessions
        .where(
          (s) =>
              s.date.year == day.year &&
              s.date.month == day.month &&
              s.date.day == day.day,
        )
        .fold(0, (sum, s) => sum + s.durationMinutes);
  }

  /// Tarefas com dueDate nesse dia
  List<Task> _tasksFor(DateTime day, List<Task> tasks) {
    return tasks.where((t) {
      if (t.dueDate == null) return false;
      return t.dueDate!.year == day.year &&
          t.dueDate!.month == day.month &&
          t.dueDate!.day == day.day;
    }).toList();
  }

  /// Tarefas concluídas nesse dia
  List<Task> _completedFor(DateTime day, List<Task> tasks) {
    return tasks.where((t) {
      if (!t.isDone || t.completedAt == null) return false;
      final d = t.completedAt!;
      return d.year == day.year && d.month == day.month && d.day == day.day;
    }).toList();
  }

  /// Cor do heatmap baseada em minutos de foco
  Color _heatColor(int minutes) {
    if (minutes == 0) return const Color(0xFF1C1C1E);
    if (minutes < 20) return const Color(0xFF3B1F6E);
    if (minutes < 45) return const Color(0xFF5A2DB5);
    if (minutes < 90) return const Color(0xFF7C3FE8);
    return const Color(0xFFAB6FFF); // > 90 min: roxo brilhante
  }

  bool _isToday(DateTime day) {
    final now = DateTime.now();
    return day.year == now.year && day.month == now.month && day.day == now.day;
  }

  // ================= BOTTOM SHEET DE DETALHES =================

  void _showDayDetails(
    BuildContext context,
    DateTime day,
    int focusMinutes,
    List<Task> dayTasks,
    List<Task> completedTasks,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1C1C1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder:
          (_) => DraggableScrollableSheet(
            initialChildSize: 0.55,
            minChildSize: 0.35,
            maxChildSize: 0.9,
            expand: false,
            builder:
                (_, controller) => ListView(
                  controller: controller,
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
                  children: [
                    // Handle
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Data
                    Text(
                      '${_weekday(day.weekday)}, ${day.day} de ${_monthName(day.month)} de ${day.year}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Stats rápidas
                    Row(
                      children: [
                        _statChip(
                          Icons.timer,
                          '$focusMinutes min',
                          const Color(0xFF7C3FE8),
                        ),
                        const SizedBox(width: 10),
                        _statChip(
                          Icons.check_circle,
                          '${completedTasks.length} feitas',
                          Colors.green,
                        ),
                        const SizedBox(width: 10),
                        _statChip(
                          Icons.task_alt,
                          '${dayTasks.length} agendadas',
                          Colors.orangeAccent,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Tarefas agendadas para esse dia
                    if (dayTasks.isNotEmpty) ...[
                      const Text(
                        '📌 Tarefas deste dia',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...dayTasks.map((t) => _taskTile(t)),
                      const SizedBox(height: 16),
                    ],

                    // Tarefas concluídas nesse dia
                    if (completedTasks.isNotEmpty) ...[
                      const Text(
                        '✅ Concluídas neste dia',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...completedTasks.map((t) => _taskTile(t, done: true)),
                    ],

                    if (dayTasks.isEmpty &&
                        completedTasks.isEmpty &&
                        focusMinutes == 0)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Text(
                            'Nenhuma atividade neste dia.',
                            style: TextStyle(color: Colors.white38),
                          ),
                        ),
                      ),
                  ],
                ),
          ),
    );
  }

  Widget _statChip(IconData icon, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _taskTile(Task t, {bool done = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2E),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(
            done ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 16,
            color: done ? Colors.greenAccent : Colors.white38,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              t.title,
              style: TextStyle(
                color: done ? Colors.white54 : Colors.white,
                decoration: done ? TextDecoration.lineThrough : null,
                fontSize: 13,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.deepPurpleAccent.withOpacity(0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              t.category,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.deepPurpleAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BrainProProvider>(context);
    final sessions = provider.sessions;
    final tasks = provider.tasks;

    // Dias do mês
    final firstDay = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    final daysInMonth =
        DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0).day;

    // Offset: weekday 1=Mon ... 7=Sun → ajuste para começar na segunda
    final startOffset = (firstDay.weekday - 1) % 7;

    // Máximo de minutos no mês (para normalizar heatmap)
    int maxMinutes = 1;
    for (int d = 1; d <= daysInMonth; d++) {
      final mins = _focusMinutesFor(
        DateTime(_focusedMonth.year, _focusedMonth.month, d),
        sessions,
      );
      if (mins > maxMinutes) maxMinutes = mins;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Calendário')),
      body: Column(
        children: [
          // ===== NAVEGAÇÃO MÊS =====
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: _prevMonth,
                ),
                Text(
                  '${_monthName(_focusedMonth.month)} ${_focusedMonth.year}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: _nextMonth,
                ),
              ],
            ),
          ),

          // ===== CABEÇALHO DIAS DA SEMANA =====
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children:
                  const ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom']
                      .map(
                        (d) => SizedBox(
                          width: 40,
                          child: Center(
                            child: Text(
                              d,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.white38,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
            ),
          ),

          const SizedBox(height: 6),

          // ===== GRADE DO CALENDÁRIO =====
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  childAspectRatio: 0.85,
                  crossAxisSpacing: 4,
                  mainAxisSpacing: 4,
                ),
                itemCount: startOffset + daysInMonth,
                itemBuilder: (context, index) {
                  // Células vazias do offset
                  if (index < startOffset) return const SizedBox.shrink();

                  final dayNumber = index - startOffset + 1;
                  final day = DateTime(
                    _focusedMonth.year,
                    _focusedMonth.month,
                    dayNumber,
                  );

                  final focusMins = _focusMinutesFor(day, sessions);
                  final dayTasks = _tasksFor(day, tasks);
                  final doneTasks = _completedFor(day, tasks);
                  final today = _isToday(day);
                  final hasTask = dayTasks.isNotEmpty || doneTasks.isNotEmpty;

                  return GestureDetector(
                    onTap:
                        () => _showDayDetails(
                          context,
                          day,
                          focusMins,
                          dayTasks,
                          doneTasks,
                        ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: _heatColor(focusMins),
                        borderRadius: BorderRadius.circular(10),
                        border:
                            today
                                ? Border.all(
                                  color: Colors.deepPurpleAccent,
                                  width: 2,
                                )
                                : null,
                      ),
                      child: Stack(
                        children: [
                          // Número do dia
                          Center(
                            child: Text(
                              '$dayNumber',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight:
                                    today ? FontWeight.bold : FontWeight.normal,
                                color:
                                    focusMins > 0
                                        ? Colors.white
                                        : Colors.white54,
                              ),
                            ),
                          ),

                          // Indicador de tarefa (ponto no canto inferior)
                          if (hasTask)
                            Positioned(
                              bottom: 4,
                              right: 0,
                              left: 0,
                              child: Center(
                                child: Container(
                                  width: 5,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    color:
                                        doneTasks.isNotEmpty
                                            ? Colors.greenAccent
                                            : Colors.orangeAccent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ),

                          // Minutos de foco (se > 0)
                          if (focusMins > 0)
                            Positioned(
                              top: 3,
                              right: 3,
                              child: Text(
                                '${focusMins}m',
                                style: const TextStyle(
                                  fontSize: 7,
                                  color: Colors.white70,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // ===== LEGENDA =====
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _legendItem(const Color(0xFF1C1C1E), 'Sem foco'),
                const SizedBox(width: 12),
                _legendItem(const Color(0xFF3B1F6E), '< 20min'),
                const SizedBox(width: 12),
                _legendItem(const Color(0xFF7C3FE8), '< 90min'),
                const SizedBox(width: 12),
                _legendItem(const Color(0xFFAB6FFF), '90min+'),
                const SizedBox(width: 16),
                const Icon(Icons.circle, size: 7, color: Colors.greenAccent),
                const SizedBox(width: 4),
                const Text(
                  'Feita',
                  style: TextStyle(fontSize: 11, color: Colors.white38),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.circle, size: 7, color: Colors.orangeAccent),
                const SizedBox(width: 4),
                const Text(
                  'Agendada',
                  style: TextStyle(fontSize: 11, color: Colors.white38),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: Colors.white12),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Colors.white38),
        ),
      ],
    );
  }

  // ================= STRINGS =================

  String _monthName(int m) {
    const names = [
      '',
      'Janeiro',
      'Fevereiro',
      'Março',
      'Abril',
      'Maio',
      'Junho',
      'Julho',
      'Agosto',
      'Setembro',
      'Outubro',
      'Novembro',
      'Dezembro',
    ];
    return names[m];
  }

  String _weekday(int w) {
    const names = [
      '',
      'Segunda',
      'Terça',
      'Quarta',
      'Quinta',
      'Sexta',
      'Sábado',
      'Domingo',
    ];
    return names[w];
  }
}
