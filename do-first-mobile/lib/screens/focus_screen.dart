import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../theme/app_theme.dart';
import '../core/services/session_service.dart';
import '../models/task.dart';
import 'complete_screen.dart';

class FocusScreen extends StatefulWidget {
  final Task task;
  const FocusScreen({super.key, required this.task});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  static const int totalSeconds = 25 * 60;
  int _timeLeft = totalSeconds;
  bool _running = false;
  Timer? _timer;
  bool _sessionStarted = false;

  String? _activeTaskId;

  @override
  void initState() {
    super.initState();
    checkActiveSession();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // ================= API SAFE =================

  Future<void> checkActiveSession() async {
    try {
      final token = await SessionService.getToken();

      final res = await http.get(
        Uri.parse("http://localhost:3000/api/v1/focus/active"),
        headers: {"Authorization": "Bearer $token"},
      );

      if (res.statusCode != 200 || res.body.isEmpty || res.body == "null") {
        return;
      }

      final data = jsonDecode(res.body);

      if (data == null) return;

      final started = DateTime.parse(data['started_at']);
      final now = DateTime.now();
      final diff = now.difference(started).inSeconds;
      final remaining = totalSeconds - diff;

      _activeTaskId = data['task_id']?.toString();

      if (_activeTaskId != widget.task.id.toString()) {
        _showLockedDialog();
        return;
      }

      setState(() {
        _sessionStarted = true;
        _running = true;
        _timeLeft = remaining > 0 ? remaining : 0;
      });

      startTimer();
    } catch (e) {
      print("ACTIVE ERROR: $e");
    }
  }

  Future<void> startFocusSession() async {
    final token = await SessionService.getToken();

    final res = await http.post(
      Uri.parse("http://localhost:3000/api/v1/focus/start"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode({
        "task_id": widget.task.id.toString(),
      }),
    );

    if (res.statusCode != 201) {
      print("START ERROR: ${res.body}");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal start: ${res.body}")),
      );
      return;
    }

    final data = jsonDecode(res.body);
    if (data == null || data['id'] == null) return;

    _sessionStarted = true;
    _activeTaskId = data['task_id']?.toString();
  }

  Future<void> endFocusSession() async {
  try {
    final token = await SessionService.getToken();

    // ✅ END FOCUS SESSION
    await http.post(
      Uri.parse("http://localhost:3000/api/v1/focus/end"),
      headers: {"Authorization": "Bearer $token"},
    );

    // 🔥 WAJIB — COMPLETE TASK
    await http.patch(
      Uri.parse(
        "http://localhost:3000/api/v1/tasks/${widget.task.id}/complete",
      ),
      headers: {"Authorization": "Bearer $token"},
    );

    _activeTaskId = null;

  } catch (e) {
    print("END ERROR: $e");
  }
}
  // ================= TIMER =================

  void startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) async {
      if (_timeLeft > 0) {
        setState(() => _timeLeft--);
      } else {
        _timer?.cancel();
        _running = false;
        await endFocusSession();
        setState(() => _timeLeft = totalSeconds);
      }
    });
  }

  Future<void> _toggleTimer() async {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
    } else {
      if (_activeTaskId != null && _activeTaskId != widget.task.id.toString()) {
        _showLockedDialog();
        return;
      }

      if (!_sessionStarted) {
        await startFocusSession();

        if (!_sessionStarted) return; // 🔥 WAJIB
      }

      setState(() => _running = true);
      startTimer();
    }
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _timeLeft = totalSeconds;
      _sessionStarted = false;
    });

    _activeTaskId = null;
  }

  // ================= UI =================

  String get _timeString {
    final m = (_timeLeft ~/ 60).toString().padLeft(2, '0');
    final s = (_timeLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  double get _progress => _timeLeft / totalSeconds;

  void _showLockedDialog() {
    Future.microtask(() {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: const Text("Session Masih Berjalan"),
          content: const Text(
            "Kamu sedang fokus di task lain.\nSelesaikan dulu sebelum membuka task ini.",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text("OK"),
            ),
          ],
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    // ⚠️ UI TIDAK DIUBAH SAMA SEKALI
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF64748B)),
          onPressed: () => Navigator.pop(context, true),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Text(
              'CURRENTLY FOCUSING',
              style: TextStyle(
                color: Color(0xFF4338CA),
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.task.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildTag(Icons.timer_outlined, "Focus: 25m",
                    const Color(0xFF4338CA)),
                const SizedBox(width: 8),
                _buildTag(Icons.coffee_outlined, "Break: 5m",
                    const Color(0xFF64748B).withOpacity(0.1),
                    textColor: const Color(0xFF64748B)),
              ],
            ),
            const Spacer(),
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 280,
                    height: 280,
                    child: CustomPaint(
                      painter: SegmentedTimerPainter(progress: _progress),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _timeString,
                        style: const TextStyle(
                          fontSize: 80,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF1E293B),
                          letterSpacing: -2,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.circle,
                              size: 8, color: Color(0xFF4338CA)),
                          const SizedBox(width: 6),
                          Text(
                            _running ? 'Focus Session' : 'Paused',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF4338CA),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: _toggleTimer,
                    icon: Icon(_running ? Icons.pause : Icons.play_arrow),
                    label: Text(_running ? "Pause" : "Start"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                      elevation: 0,
                      textStyle: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 1,
                  child: OutlinedButton.icon(
                    onPressed: _resetTimer,
                    icon: const Icon(Icons.refresh),
                    label: const Text("Reset"),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      side: BorderSide.none,
                      backgroundColor: const Color(0xFFF1F5F9),
                      foregroundColor: const Color(0xFF1E293B),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                      textStyle: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  await endFocusSession();

                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CompleteScreen(task: widget.task),
                    ),
                  );

                  // INI PERBAIKANNYA: Teruskan result ke TaskListScreen
                  if (result == true) {
                    if (context.mounted) Navigator.pop(context, true);
                  }
                },
                icon: const Icon(Icons.check_circle),
                label: const Text("Task's Finished"),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  side: const BorderSide(color: Color(0xFF6366F1), width: 2),
                  foregroundColor: const Color(0xFF4338CA),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  textStyle: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              "Marking this as finished will archive the task.",
              style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(IconData icon, String label, Color bgColor,
      {Color textColor = Colors.white}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: textColor),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  color: textColor, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class SegmentedTimerPainter extends CustomPainter {
  final double progress;
  SegmentedTimerPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 8.0;

    final paintBase = Paint()
      ..color = const Color(0xFFF1F5F9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final paintActive = Paint()
      ..color = const Color(0xFF6366F1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, paintBase);

    double startAngle = -pi / 2;
    double totalAngle = 2 * pi * (1 - progress);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      totalAngle,
      false,
      paintActive,
    );
  }

  @override
  bool shouldRepaint(SegmentedTimerPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
