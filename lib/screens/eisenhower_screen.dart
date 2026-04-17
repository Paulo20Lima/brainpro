import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/brain_pro_provider.dart';
import '../models/task_model.dart';

class EisenhowerScreen extends StatelessWidget {
  const EisenhowerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BrainProProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Matriz de Prioridades")),
      body: Padding(
        padding: const EdgeInsets.all(8),
        child: GridView.count(
          crossAxisCount: 2,
          children: [
            _buildQuadrant(
              "🔥 Fazer Agora",
              Colors.red,
              (t) => t.importance && t.urgency,
              provider.tasks,
            ),
            _buildQuadrant(
              "⭐ Planejar",
              Colors.blue,
              (t) => t.importance && !t.urgency,
              provider.tasks,
            ),
            _buildQuadrant(
              "⚡ Delegar",
              Colors.orange,
              (t) => !t.importance && t.urgency,
              provider.tasks,
            ),
            _buildQuadrant(
              "🗑 Eliminar",
              Colors.grey,
              (t) => !t.importance && !t.urgency,
              provider.tasks,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuadrant(
    String title,
    Color color,
    bool Function(Task) filter,
    List<Task> tasks,
  ) {
    final filtered = tasks.where(filter).toList();

    return Card(
      color: color.withOpacity(0.1),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            color: color,
            child: Text(title, style: const TextStyle(color: Colors.white)),
          ),
          Expanded(
            child:
                filtered.isEmpty
                    ? const Center(child: Text("Nenhuma"))
                    : ListView(
                      children:
                          filtered
                              .map((t) => ListTile(title: Text(t.title)))
                              .toList(),
                    ),
          ),
        ],
      ),
    );
  }
}
