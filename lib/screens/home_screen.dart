import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/brain_pro_provider.dart';
import '../screens/focus_screen.dart';
import '../screens/eisenhower_screen.dart';
import '../screens/report_screen.dart';
import '../screens/calendar_screen.dart';
import '../models/task_model.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BrainProProvider>(context);
    final completedCount = provider.tasks.where((t) => t.isDone).length;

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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStat("Foco", "${provider.todayFocusMinutes} min"),
                    _divider(),
                    _buildStat("🔥", "${provider.streak}"),
                    _divider(),
                    _buildStat("✅", "$completedCount"),
                  ],
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () => _showGoalDialog(context, provider),
                  child: Text(
                    "Meta diária: ${provider.dailyGoalMinutes} min ✏️",
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: provider.goalProgress,
                    minHeight: 8,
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
                } else {
                  _showTaskSelection(context, provider);
                }
              },
              child: const Text("START NOW"),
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

  Widget _buildStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        Text(label, style: const TextStyle(color: Colors.white54)),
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
