import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/brain_pro_provider.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BrainProProvider>(context);
    final data = provider.getLast7DaysFocus();

    return Scaffold(
      appBar: AppBar(title: const Text("Relatórios")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _streakCard(provider),
            const SizedBox(height: 12),

            _taskSummary(provider),
            const SizedBox(height: 12),

            _focusToday(provider),
            const SizedBox(height: 20),

            _chart(data),
            const SizedBox(height: 20),

            _insights(provider),
            const SizedBox(height: 20),

            _upcoming(provider),
          ],
        ),
      ),
    );
  }

  // ================= STREAK =================

  Widget _streakCard(provider) {
    return _card(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text("🔥 Streak"),
          Text(
            "${provider.streak} dias",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  // ================= RESUMO =================

  Widget _taskSummary(provider) {
    final done = provider.completedTasks.length;

    return _card(
      color: Colors.green.withOpacity(0.15),
      child: Column(
        children: [
          Text("✅ $done tarefas concluídas"),
          const SizedBox(height: 6),
          Text(
            _motivation(done),
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  // ================= FOCO =================

  Widget _focusToday(provider) {
    final tasks = provider.getTodayCompletedTasks();

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Foco hoje"),
          const SizedBox(height: 8),

          LinearProgressIndicator(value: provider.goalProgress, minHeight: 10),

          const SizedBox(height: 6),
          Text("${provider.todayFocusMinutes} min"),

          const SizedBox(height: 10),
          const Text("Tarefas feitas:"),

          if (tasks.isEmpty)
            const Text("Nenhuma ainda")
          else
            ...tasks.map((t) => Text("• ${t.title}")),
        ],
      ),
    );
  }

  // ================= GRÁFICO =================

  Widget _chart(Map<String, int> data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Últimos 7 dias"),
        const SizedBox(height: 10),
        SizedBox(
          height: 200,
          child: BarChart(
            BarChartData(
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      final keys = data.keys.toList();
                      if (value.toInt() >= keys.length) return const Text('');
                      return Text(keys[value.toInt()]);
                    },
                  ),
                ),
              ),
              barGroups: _bars(data),
            ),
          ),
        ),
      ],
    );
  }

  List<BarChartGroupData> _bars(Map<String, int> data) {
    int i = 0;

    return data.entries.map((e) {
      return BarChartGroupData(
        x: i++,
        barRods: [BarChartRodData(toY: e.value.toDouble(), width: 12)],
      );
    }).toList();
  }

  // ================= INSIGHTS =================

  Widget _insights(provider) {
    final most = provider.getMostCompletedTask();
    final worst = provider.getMostProcrastinatedTask();

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Insights"),
          const SizedBox(height: 8),

          Text(
            most != null
                ? "🔥 Mais produtiva: ${most.title}"
                : "Sem dados ainda",
          ),

          Text(worst != null ? "⚠️ Mais ignorada: ${worst.title}" : ""),
        ],
      ),
    );
  }

  // ================= FUTURAS =================

  Widget _upcoming(provider) {
    final tasks = provider.upcomingTasks;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Próximas tarefas"),
        const SizedBox(height: 10),

        if (tasks.isEmpty)
          const Text("Nenhuma tarefa futura")
        else
          ...tasks.map(
            (t) => ListTile(
              title: Text(t.title),
              subtitle: Text("${t.category} • ${_date(t.dueDate)}"),
            ),
          ),
      ],
    );
  }

  // ================= UI =================

  Widget _card({required Widget child, Color? color}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color ?? const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }

  // ================= UTILS =================

  String _motivation(int d) {
    if (d == 0) return "Comece hoje 💪";
    if (d < 3) return "Bom começo 🚀";
    if (d < 6) return "Produtivo 🔥";
    return "Nível absurdo 🧠⚡";
  }

  String _date(DateTime? d) {
    if (d == null) return "Sem data";
    return "${d.day}/${d.month}";
  }
}
