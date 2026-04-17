import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task_model.dart';
import '../models/focus_session_model.dart';
import '../providers/brain_pro_provider.dart';

class FocusScreen extends StatefulWidget {
  final Task task;
  final int durationMinutes;

  const FocusScreen({
    super.key,
    required this.task,
    required this.durationMinutes,
  });

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  late int _seconds;
  Timer? _timer;
  late DateTime _start;

  @override
  void initState() {
    super.initState();
    _seconds = widget.durationMinutes * 60;
    _start = DateTime.now();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_seconds > 0) {
        setState(() => _seconds--);
      } else {
        _finishSession();
      }
    });
  }

  void _finishSession() {
    _timer?.cancel();

    final provider = Provider.of<BrainProProvider>(context, listen: false);

    provider.addSession(
      FocusSession(
        taskId: widget.task.id,
        startTime: _start,
        endTime: DateTime.now(),
      ),
    );

    provider.completePomodoro();

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          provider.isLongBreak
              ? "Pausa longa (15-30 min) 🧘"
              : "Pausa curta (5 min) ☕",
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTime() {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return "$m:$s";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              widget.task.title,
              style: const TextStyle(color: Colors.white, fontSize: 22),
            ),
            const SizedBox(height: 40),
            Text(
              _formatTime(),
              style: const TextStyle(
                color: Colors.red,
                fontSize: 72,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 40),
            TextButton(
              onPressed: _finishSession,
              child: const Text("PARAR", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
