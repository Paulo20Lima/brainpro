import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../models/task_model.dart';
import '../models/focus_session_model.dart';
import '../providers/brain_pro_provider.dart';
import '../services/dnd_service.dart';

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

  bool _isPaused = false;

  @override
  void initState() {
    super.initState();
    _seconds = widget.durationMinutes * 60;
    _start = DateTime.now();

    _enableDnd(); // 🔥 ativa foco automaticamente
    WakelockPlus.enable(); // 🔓 mantém a tela ligada durante o foco
    _startTimer();
  }

  // ================= TIMER =================

  void _startTimer() {
    _timer?.cancel(); // evita múltiplos timers

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_seconds > 0 && !_isPaused) {
        setState(() => _seconds--);
      } else if (_seconds == 0) {
        _finishSession();
      }
    });
  }

  Future<void> _togglePause() async {
    setState(() => _isPaused = !_isPaused);

    if (_isPaused) {
      _timer?.cancel();
      await _disableDnd(); // 🔔 pausa libera notificações
      await WakelockPlus.disable(); // libera a tela ao pausar
    } else {
      _startTimer();
      await _enableDnd(); // 🔕 volta foco
      await WakelockPlus.enable(); // volta a manter ligada
    }
  }

  // ================= DND =================

  Future<void> _enableDnd() async {
    await DndService.instance.enable();
  }

  Future<void> _disableDnd() async {
    await DndService.instance.disable();
  }

  // ================= FINALIZAR =================

  Future<void> _finishSession() async {
    _timer?.cancel();
    await _disableDnd(); // sempre desativa
    await WakelockPlus.disable(); // libera a tela ao finalizar

    final provider = Provider.of<BrainProProvider>(context, listen: false);

    provider.addSession(
      FocusSession(
        taskId: widget.task.id,
        startTime: _start,
        endTime: DateTime.now(),
      ),
    );

    provider.completePomodoro();

    if (!mounted) return;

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
    _disableDnd(); // failsafe
    WakelockPlus.disable(); // failsafe
    super.dispose();
  }

  // ================= UI =================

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

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: _togglePause,
                  child: Text(_isPaused ? "RETOMAR" : "PAUSAR"),
                ),

                const SizedBox(width: 20),

                ElevatedButton(
                  onPressed: _finishSession,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  child: const Text("PARAR"),
                ),
              ],
            ),

            const SizedBox(height: 20),

            if (_isPaused)
              const Text("Pausado", style: TextStyle(color: Colors.white54)),
          ],
        ),
      ),
    );
  }
}
