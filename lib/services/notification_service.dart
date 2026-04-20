import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/task_model.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._();
  NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();

  // ================= INIT =================

  Future<void> init() async {
    tz.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );

    // Pede permissão no Android 13+
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  // ================= DETALHES DO CANAL =================

  NotificationDetails get _details => const NotificationDetails(
    android: AndroidNotificationDetails(
      'brainpro_channel',
      'BrainPro',
      channelDescription: 'Lembretes de tarefas',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    ),
  );

  // ================= MOSTRAR AGORA =================

  Future<void> show(String title, String body, {int id = 0}) async {
    await _plugin.show(id, title, body, _details);
  }

  // ================= AGENDAR (hora específica) =================

  Future<void> scheduleAt({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    // Não agenda no passado
    if (scheduledDate.isBefore(DateTime.now())) return;

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      _details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  // ================= CANCELAR =================

  Future<void> cancel(int id) async {
    await _plugin.cancel(id);
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  // ================= NOTIFICAR TAREFA ADICIONADA PARA HOJE =================

  Future<void> notifyTaskDueToday(Task task) async {
    // Notificação imediata
    await show('⏰ Tarefa para hoje', task.title, id: task.id.hashCode);

    // Agenda um lembrete às 9h se ainda não passou
    final now = DateTime.now();
    final reminder = DateTime(now.year, now.month, now.day, 9, 0);

    if (now.isBefore(reminder)) {
      await scheduleAt(
        id: task.id.hashCode + 1,
        title: '📋 Lembrete: ${task.title}',
        body: 'Você tem uma tarefa para hoje!',
        scheduledDate: reminder,
      );
    }
  }

  // ================= CHECAR TODAS AS TAREFAS DE HOJE =================

  Future<void> checkTodayTasks(List<Task> tasks) async {
    final today = DateTime.now();

    final todayTasks =
        tasks.where((t) {
          if (t.isDone || t.dueDate == null) return false;
          final d = t.dueDate!;
          return d.year == today.year &&
              d.month == today.month &&
              d.day == today.day;
        }).toList();

    if (todayTasks.isEmpty) return;

    if (todayTasks.length == 1) {
      await show(
        '📋 BrainPro',
        'Tarefa para hoje: ${todayTasks.first.title}',
        id: 9999,
      );
    } else {
      await show(
        '📋 BrainPro',
        'Você tem ${todayTasks.length} tarefas para hoje!',
        id: 9999,
      );
    }
  }

  // ================= HELPER =================

  bool isDueToday(DateTime? date) {
    if (date == null) return false;
    final today = DateTime.now();
    return date.year == today.year &&
        date.month == today.month &&
        date.day == today.day;
  }
}
