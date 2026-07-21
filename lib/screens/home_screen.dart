import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/brain_pro_provider.dart';
import '../screens/focus_screen.dart';
import '../screens/eisenhower_screen.dart';
import '../screens/report_screen.dart';
import '../screens/calendar_screen.dart';
import '../screens/about_screen.dart';
import '../models/task_model.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BrainProProvider>(context);
    final completedCount = provider.completedTasks.length;
    final pendingCount = provider.pendingTasks.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text("BrainPro"),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            tooltip: 'Calendário',
            onPressed:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CalendarScreen()),
                ),
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: 'Relatórios',
            onPressed:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ReportScreen()),
                ),
          ),
          IconButton(
            icon: const Icon(Icons.grid_view),
            tooltip: 'Matriz de prioridades',
            onPressed:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EisenhowerScreen()),
                ),
          ),
          // ── MENU MAIS ────────────────────────────
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            color: const Color(0xFF1C1C1E),
            onSelected: (value) {
              if (value == 'sobre') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AboutScreen()),
                );
              }
            },
            itemBuilder:
                (_) => [
                  const PopupMenuItem(
                    value: 'sobre',
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 18,
                          color: Colors.white70,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Sobre o BrainPro',
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ],
          ),
        ],
      ),

      body: Column(
        children: [
          // 🔥 RESUMO
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF1C1C1E),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                // Linha 1: foco | streak | concluídas
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStat("Foco", "${provider.todayFocusMinutes} min"),
                    _divider(),
                    _buildStat("🔥 Streak", "${provider.streak}"),
                    _divider(),
                    _buildStat("✅ Feitas", "$completedCount"),
                  ],
                ),

                const SizedBox(height: 14),
                const Divider(color: Colors.white12, height: 1),
                const SizedBox(height: 14),

                // Linha 2: pendentes | progresso do dia
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStat("⏳ Pendentes", "$pendingCount"),
                    _divider(),
                    _buildStatProgress(provider),
                  ],
                ),

                const SizedBox(height: 14),

                // 🎯 Meta diária (caixinha estilo input)
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _showGoalDialog(context, provider),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A2A2E),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white24, width: 1),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.flag_outlined,
                            size: 18,
                            color: Colors.white54,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Meta diária",
                                  style: TextStyle(
                                    color: Colors.white54,
                                    fontSize: 11,
                                  ),
                                ),
                                Text(
                                  "${provider.dailyGoalMinutes} minutos",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.edit,
                            size: 16,
                            color: Colors.deepPurpleAccent,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: provider.goalProgress,
                    minHeight: 8,
                    backgroundColor: Colors.white12,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      provider.goalProgress >= 1.0
                          ? Colors.greenAccent
                          : Colors.deepPurpleAccent,
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // 🔄 Botão Recomeçar hoje
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text("Recomeçar hoje"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white54,
                      side: const BorderSide(color: Colors.white24),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      textStyle: const TextStyle(fontSize: 13),
                    ),
                    onPressed: () => _confirmResetDay(context, provider),
                  ),
                ),
              ],
            ),
          ),

          // 🚀 START NOW
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 60),
              ),
              onPressed: () {
                final task = provider.getAutoTask();
                if (task != null) {
                  _showTimePicker(context, task);
                } else if (provider.pendingTasks.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Nenhuma tarefa criada, crie uma no + para usar o pomodoro',
                      ),
                    ),
                  );
                } else {
                  _showTaskSelection(context, provider);
                }
              },
              child: const Text("INICIAR TAREFA"),
            ),
          ),

          const SizedBox(height: 10),
          const Divider(),

          // 📋 LISTA
          Expanded(
            child:
                provider.tasks.isEmpty
                    ? const Center(
                      child: Text(
                        "Nenhuma tarefa ainda",
                        style: TextStyle(color: Colors.white54),
                      ),
                    )
                    : ListView.builder(
                      itemCount: provider.tasks.length,
                      itemBuilder: (context, i) {
                        final t = provider.tasks[i];

                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: ListTile(
                            leading: Checkbox(
                              value: t.isDone,
                              onChanged: (val) async {
                                await provider.toggleDone(t.id);
                              },
                            ),
                            title: Text(
                              t.title,
                              style: TextStyle(
                                decoration:
                                    t.isDone
                                        ? TextDecoration.lineThrough
                                        : null,
                              ),
                            ),
                            subtitle: Text(
                              "${_getLabel(t)} • ${t.category}"
                              "${t.dueDate != null ? " • ${_formatDate(t.dueDate)}" : ""}",
                            ),
                            trailing: SizedBox(
                              width: 96,
                              child: Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    onPressed:
                                        () =>
                                            _showEditTask(context, provider, t),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete),
                                    onPressed: () async {
                                      final confirm = await _confirmDelete(
                                        context,
                                      );
                                      if (confirm) {
                                        await provider.deleteTask(t.id);
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTask(context, provider),
        child: const Icon(Icons.add),
      ),
    );
  }

  // ================= RECOMEÇAR HOJE =================

  void _confirmResetDay(BuildContext context, BrainProProvider provider) {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            backgroundColor: const Color(0xFF1C1C1E),
            title: const Text("Recomeçar hoje?"),
            content: const Text(
              "As sessões de foco e tarefas concluídas hoje serão zeradas.\n\n"
              "O histórico de outros dias fica intacto. 👍",
              style: TextStyle(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancelar"),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurpleAccent,
                ),
                onPressed: () async {
                  Navigator.pop(context);
                  await provider.resetDay();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Dia reiniciado! Bora de novo 💪'),
                      ),
                    );
                  }
                },
                child: const Text("Recomeçar"),
              ),
            ],
          ),
    );
  }

  // ================= FORMAT =================

  String _formatDate(DateTime? date) {
    if (date == null) return "";
    return "${date.day}/${date.month}/${date.year}";
  }

  // ================= META =================

  void _showGoalDialog(BuildContext context, BrainProProvider provider) {
    final controller = TextEditingController(
      text: provider.dailyGoalMinutes.toString(),
    );

    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            backgroundColor: const Color(0xFF1C1C1E),
            title: const Text("Meta diária"),
            content: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: const InputDecoration(
                suffixText: "min",
                suffixStyle: TextStyle(color: Colors.white54),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancelar"),
              ),
              ElevatedButton(
                onPressed: () async {
                  final value = int.tryParse(controller.text);
                  if (value != null && value > 0) {
                    await provider.setDailyGoal(value);
                  }
                  if (context.mounted) Navigator.pop(context);
                },
                child: const Text("Salvar"),
              ),
            ],
          ),
    );
  }

  // ================= ADD TASK =================

  void _showAddTask(BuildContext context, BrainProProvider provider) {
    String title = "";
    bool importance = false;
    bool urgency = false;
    String selectedCategory = "Trabalho";
    String customCategory = "";
    DateTime? selectedDate;
    final categories = ["Trabalho", "Estudos", "Dia a Dia", "Outros"];

    showDialog(
      context: context,
      builder:
          (_) => StatefulBuilder(
            builder:
                (context, setState) => AlertDialog(
                  backgroundColor: const Color(0xFF1C1C1E),
                  title: const Text("Nova Tarefa"),
                  content: SingleChildScrollView(
                    child: Column(
                      children: [
                        TextField(
                          decoration: const InputDecoration(
                            labelText: "Título",
                          ),
                          onChanged: (val) => title = val,
                        ),
                        DropdownButtonFormField(
                          value: selectedCategory,
                          items:
                              categories
                                  .map(
                                    (c) => DropdownMenuItem(
                                      value: c,
                                      child: Text(c),
                                    ),
                                  )
                                  .toList(),
                          onChanged:
                              (val) => setState(
                                () => selectedCategory = val.toString(),
                              ),
                        ),
                        if (selectedCategory == "Outros")
                          TextField(
                            decoration: const InputDecoration(
                              labelText: "Categoria",
                            ),
                            onChanged: (val) => customCategory = val,
                          ),
                        ListTile(
                          title: Text(
                            selectedDate != null
                                ? "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}"
                                : "Selecionar data",
                          ),
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime.now(),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) {
                              setState(() => selectedDate = picked);
                            }
                          },
                        ),
                        SwitchListTile(
                          title: const Text("Importante"),
                          value: importance,
                          onChanged: (val) => setState(() => importance = val),
                        ),
                        SwitchListTile(
                          title: const Text("Urgente"),
                          value: urgency,
                          onChanged: (val) => setState(() => urgency = val),
                        ),
                      ],
                    ),
                  ),
                  actions: [
                    ElevatedButton(
                      onPressed: () async {
                        if (title.isNotEmpty) {
                          final category =
                              selectedCategory == "Outros"
                                  ? customCategory
                                  : selectedCategory;
                          await provider.addTask(
                            title,
                            importance,
                            urgency,
                            category,
                            selectedDate,
                          );
                          if (context.mounted) Navigator.pop(context);
                        }
                      },
                      child: const Text("Salvar"),
                    ),
                  ],
                ),
          ),
    );
  }

  // ================= EDIT =================

  void _showEditTask(
    BuildContext context,
    BrainProProvider provider,
    Task task,
  ) {
    final controller = TextEditingController(text: task.title);
    bool importance = task.importance;
    bool urgency = task.urgency;
    DateTime? date = task.dueDate;
    String category = task.category;
    String customCategory = "";
    final categories = ["Trabalho", "Estudos", "Dia a Dia", "Outros"];

    showDialog(
      context: context,
      builder:
          (_) => StatefulBuilder(
            builder:
                (context, setState) => AlertDialog(
                  backgroundColor: const Color(0xFF1C1C1E),
                  title: const Text("Editar"),
                  content: SingleChildScrollView(
                    child: Column(
                      children: [
                        TextField(controller: controller),
                        DropdownButtonFormField(
                          value: category,
                          items:
                              categories
                                  .map(
                                    (c) => DropdownMenuItem(
                                      value: c,
                                      child: Text(c),
                                    ),
                                  )
                                  .toList(),
                          onChanged:
                              (val) =>
                                  setState(() => category = val.toString()),
                        ),
                        if (category == "Outros")
                          TextField(
                            decoration: const InputDecoration(
                              labelText: "Categoria",
                            ),
                            onChanged: (val) => customCategory = val,
                          ),
                        ListTile(
                          title: Text(
                            date != null
                                ? "${date!.day}/${date!.month}/${date!.year}"
                                : "Selecionar data",
                          ),
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: date ?? DateTime.now(),
                              firstDate: DateTime.now(),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) setState(() => date = picked);
                          },
                        ),
                        SwitchListTile(
                          title: const Text("Importante"),
                          value: importance,
                          onChanged: (val) => setState(() => importance = val),
                        ),
                        SwitchListTile(
                          title: const Text("Urgente"),
                          value: urgency,
                          onChanged: (val) => setState(() => urgency = val),
                        ),
                      ],
                    ),
                  ),
                  actions: [
                    ElevatedButton(
                      onPressed: () async {
                        await provider.updateTask(
                          task.id,
                          controller.text,
                          importance,
                          urgency,
                          category == "Outros" ? customCategory : category,
                          date,
                        );
                        if (context.mounted) Navigator.pop(context);
                      },
                      child: const Text("Salvar"),
                    ),
                  ],
                ),
          ),
    );
  }

  // ================= HELPERS =================

  Future<bool> _confirmDelete(BuildContext context) async {
    return await showDialog(
          context: context,
          builder:
              (_) => AlertDialog(
                backgroundColor: const Color(0xFF1C1C1E),
                title: const Text("Excluir tarefa?"),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text("Cancelar"),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text("Excluir"),
                  ),
                ],
              ),
        ) ??
        false;
  }

  void _showTimePicker(BuildContext context, Task task) {
    showModalBottomSheet(
      context: context,
      builder:
          (_) => Wrap(
            children: [
              _timeBtn(context, task, 20),
              _timeBtn(context, task, 25),
              _timeBtn(context, task, 30),
              _timeBtn(context, task, 60),
            ],
          ),
    );
  }

  Widget _timeBtn(BuildContext context, Task task, int min) {
    return ListTile(
      title: Text("$min minutos"),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FocusScreen(task: task, durationMinutes: min),
          ),
        );
      },
    );
  }

  void _showTaskSelection(BuildContext context, BrainProProvider provider) {
    final important = provider.pendingTasks.where((t) => t.importance).toList();

    showModalBottomSheet(
      context: context,
      builder:
          (_) => ListView(
            children:
                important.map((t) {
                  return ListTile(
                    title: Text(t.title),
                    onTap: () {
                      Navigator.pop(context);
                      _showTimePicker(context, t);
                    },
                  );
                }).toList(),
          ),
    );
  }

  // ================= UI HELPERS =================

  Widget _buildStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(color: Colors.white54, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildStatProgress(BrainProProvider provider) {
    final pct = (provider.goalProgress * 100).toInt();
    final color =
        pct >= 100
            ? Colors.greenAccent
            : pct >= 50
            ? Colors.amberAccent
            : Colors.white;

    return Column(
      children: [
        Text(
          "$pct%",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          "Progresso",
          style: TextStyle(color: Colors.white54, fontSize: 12),
        ),
      ],
    );
  }

  Widget _divider() => Container(height: 40, width: 1, color: Colors.white24);

  String _getLabel(Task t) {
    if (t.importance && t.urgency) return "🔥 Fazer agora";
    if (t.importance) return "⭐ Planejar";
    if (t.urgency) return "⚡ Delegar";
    return "🗑 Eliminar";
  }
}
