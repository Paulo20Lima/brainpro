import 'package:uuid/uuid.dart';

class FocusSession {
  final String id;
  final String taskId;
  final DateTime startTime;
  final DateTime endTime;

  FocusSession({
    String? id,
    required this.taskId,
    required this.startTime,
    required this.endTime,
  }) : id = id ?? const Uuid().v4();

  int get durationMinutes =>
      endTime.difference(startTime).inMinutes;

  DateTime get date =>
      DateTime(startTime.year, startTime.month, startTime.day);
}