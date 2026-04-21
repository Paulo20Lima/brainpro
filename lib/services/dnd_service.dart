import 'package:flutter_foreground_task/flutter_foreground_task.dart';

class DndService {
  static final DndService instance = DndService._();
  DndService._();

  Future<void> enable() async {
    try {
      await FlutterForegroundTask.startService(
        notificationTitle: 'BrainPro focando 🧠',
        notificationText: 'Modo foco ativo',
      );
    } catch (e) {
      print("Erro ao ativar foco: $e");
    }
  }

  Future<void> disable() async {
    try {
      await FlutterForegroundTask.stopService();
    } catch (e) {
      print("Erro ao desativar foco: $e");
    }
  }
}
