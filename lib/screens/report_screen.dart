import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/brain_pro_provider.dart';
import '../services/report_service.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  String? _selectedCategory;
  bool _isLoading = false;

  // ================= STREAK LEVEL =================

  String _getStreakLevel(int days) {
    if (days >= 30) return '🏆 Elite';
    if (days >= 15) return '🧠 Disciplina';
    if (days >= 8) return '🔥 Focado';
    if (days >= 4) return '⚡ Consistente';
    return '🔰 Iniciante';
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BrainProProvider>(context);
    final data = provider.getLast7DaysFocus();

    final categories =
        provider.upcomingTasks.map((t) => t.category).toSet().toList()..sort();

    final filteredUpcoming =
        _selectedCategory == null
            ? provider.upcomingTasks
            : provider.upcomingTasks
                .where((t) => t.category == _selectedCategory)
                .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Relatórios"),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'Compartilhar relatório',
            onPressed: _isLoading ? null : () => _share(context, provider),
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: 'Exportar PDF',
            onPressed: _isLoading ? null : () => _exportPdf(context, provider),
          ),
        ],
      ),
      body:
          _isLoading
              ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Gerando relatório...'),
                  ],
                ),
              )
              : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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

                    _upcomingHeader(categories),
                    const SizedBox(height: 10),
                    _upcoming(filteredUpcoming),

                    const SizedBox(height: 30),

                    _premiumButtons(context, provider),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
    );
  }

  // ================= EXPORTAR PDF =================

  Future<void> _exportPdf(
    BuildContext context,
    BrainProProvider provider,
  ) async {
    setState(() => _isLoading = true);
    try {
      final bytes = await ReportService.instance.generatePdf(provider);
      final path = await ReportService.instance.savePdf(bytes);

      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('PDF salvo em:\n$path'),
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'Visualizar',
              onPressed: () async {
                await ReportService.instance.previewPdf(bytes);
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erro ao gerar PDF: $e')));
      }
    }
  }

  // ================= COMPARTILHAR =================

  Future<void> _share(BuildContext context, BrainProProvider provider) async {
    setState(() => _isLoading = true);
    try {
      final bytes = await ReportService.instance.generatePdf(provider);
      await ReportService.instance.sharePdf(bytes);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erro ao compartilhar: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ================= FILTRO CATEGORIA =================

  Widget _upcomingHeader(List<String> categories) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Próximas tarefas',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        if (categories.isNotEmpty) ...[
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    label: const Text('Todas'),
                    selected: _selectedCategory == null,
                    onSelected: (_) => setState(() => _selectedCategory = null),
                  ),
                ),
                ...categories.map(
                  (cat) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: FilterChip(
                      label: Text(cat),
                      selected: _selectedCategory == cat,
                      onSelected:
                          (_) => setState(
                            () =>
                                _selectedCategory =
                                    _selectedCategory == cat ? null : cat,
                          ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  // ================= BOTÕES PREMIUM =================

  Widget _premiumButtons(BuildContext context, BrainProProvider provider) {
    return Column(
      children: [
        const Divider(),
        const SizedBox(height: 8),
        const Text(
          '📊 Relatório Completo',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text('Exportar PDF'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: Colors.deepPurpleAccent,
                ),
                onPressed:
                    _isLoading ? null : () => _exportPdf(context, provider),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.share),
                label: const Text('Compartilhar'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: Colors.purpleAccent,
                ),
                onPressed: _isLoading ? null : () => _share(context, provider),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ================= STREAK =================

  Widget _streakCard(provider) {
    final level = _getStreakLevel(provider.streak);
    return _card(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Sequência atual',
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
              const SizedBox(height: 4),
              Text(
                level,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Text(
            '${provider.streak} dias',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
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
          Text('✅ $done tarefas concluídas'),
          const SizedBox(height: 6),
          Text(
            _motivation(done),
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  // ================= FOCO HOJE =================

  Widget _focusToday(provider) {
    final tasks = provider.getTodayCompletedTasks();
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Foco hoje'),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: provider.goalProgress, minHeight: 10),
          const SizedBox(height: 6),
          Text('${provider.todayFocusMinutes} min'),
          const SizedBox(height: 10),
          const Text('Tarefas feitas:'),
          if (tasks.isEmpty)
            const Text('Nenhuma ainda')
          else
            ...tasks.map((t) => Text('• ${t.title}')),
        ],
      ),
    );
  }

  // ================= GRÁFICO =================

  Widget _chart(Map<String, int> data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Últimos 7 dias',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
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
                      return Text(
                        keys[value.toInt()],
                        style: const TextStyle(fontSize: 10),
                      );
                    },
                  ),
                ),
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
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
        barRods: [
          BarChartRodData(
            toY: e.value.toDouble(),
            width: 14,
            borderRadius: BorderRadius.circular(4),
            color: Colors.deepPurpleAccent,
          ),
        ],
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
          const Text(
            'Insights',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            most != null
                ? '🔥 Mais produtiva: ${most.title}'
                : 'Sem dados ainda',
          ),
          if (worst != null) Text('⚠️ Mais ignorada: ${worst.title}'),
        ],
      ),
    );
  }

  // ================= PRÓXIMAS TAREFAS =================

  Widget _upcoming(List tasks) {
    if (tasks.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Text(
          'Nenhuma tarefa encontrada',
          style: TextStyle(color: Colors.white54),
        ),
      );
    }

    return Column(
      children:
          tasks
              .map(
                (t) => Card(
                  margin: const EdgeInsets.only(bottom: 6),
                  child: ListTile(
                    title: Text(t.title),
                    subtitle: Text('${t.category} • ${_date(t.dueDate)}'),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.deepPurpleAccent.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        t.category,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.deepPurpleAccent,
                        ),
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
    );
  }

  // ================= UI HELPERS =================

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

  String _motivation(int d) {
    if (d == 0) return 'Comece hoje 💪';
    if (d < 3) return 'Bom começo 🚀';
    if (d < 6) return 'Produtivo 🔥';
    return 'Nível absurdo 🧠⚡';
  }

  String _date(DateTime? d) {
    if (d == null) return 'Sem data';
    return '${d.day}/${d.month}';
  }
}
