import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../theme/app_theme.dart';
import '../models/task.dart';
import '../core/services/session_service.dart';

class CompleteScreen extends StatefulWidget {
  final Task task;

  const CompleteScreen({super.key, required this.task});

  @override
  State<CompleteScreen> createState() => _CompleteScreenState();
}

class _CompleteScreenState extends State<CompleteScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  int doneTasks = 0;
  int totalTasks = 0;
  double progress = 0;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _scaleAnim = Tween<double>(begin: 0.3, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward();

    initCompleteFlow();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// ================= COMPLETE FLOW =================
  Future<void> initCompleteFlow() async {
    await completeTask();
    await fetchProgress();
  }

  /// MARK TASK COMPLETE
  Future<void> completeTask() async {
    final token = await SessionService.getToken();

    await http.patch(
      Uri.parse(
          "http://localhost:3000/api/v1/tasks/${widget.task.id}/complete"),
      headers: {"Authorization": "Bearer $token"},
    );
  }

  /// GET UPDATED PROGRESS
  Future<void> fetchProgress() async {
    final token = await SessionService.getToken();

    final res = await http.get(
      Uri.parse("http://localhost:3000/api/v1/tasks"),
      headers: {"Authorization": "Bearer $token"},
    );

    final List data = jsonDecode(res.body);
    final tasks = data.map((e) => Task.fromJson(e)).toList();

    final done = tasks.where((t) => t.isDone).length;
    final total = tasks.length;

    setState(() {
      doneTasks = done;
      totalTasks = total;
      progress = total == 0 ? 0 : done / total;
    });
  }

  /// DELETE FINISHED TASK THEN SEND REFRESH SIGNAL BACK
  Future<void> deleteTask() async {
    final token = await SessionService.getToken();

    try {
      await http.delete(
        Uri.parse("http://localhost:3000/api/v1/tasks/${widget.task.id}"),
        headers: {"Authorization": "Bearer $token"},
      );
    } catch (_) {
      // ignore errors here; task will still refresh on return
    }
  }

  Future<void> backWithRefresh() async {
    await deleteTask();
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FF),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              /// CHECK ICON
              ScaleTransition(
                scale: _scaleAnim,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [AppTheme.accentGreen, Color(0xFF00CEC9)],
                    ),
                  ),
                  child: const Center(
                    child: Text(
                      '✓',
                      style: TextStyle(
                        fontSize: 48,
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              FadeTransition(
                opacity: _fadeAnim,
                child: Column(
                  children: [

                    const Text(
                      'Great job!',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textColor,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      'You finished: ${widget.task.title}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppTheme.textMuted,
                      ),
                    ),

                    const SizedBox(height: 32),

                    /// PROGRESS CARD
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primary.withValues(alpha: 0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          const Text(
                            'Daily Progress',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textColor,
                            ),
                          ),

                          const SizedBox(height: 12),

                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Tasks Done',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                              Text(
                                '$doneTasks/$totalTasks Tasks',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primary,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 8),

                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progress,
                              backgroundColor: AppTheme.bgColor,
                              valueColor:
                                  const AlwaysStoppedAnimation<Color>(
                                      AppTheme.primary),
                              minHeight: 8,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    /// NEXT TASK BUTTON
                    GestureDetector(
                      onTap: backWithRefresh,
                      child: Container(
                        width: double.infinity,
                        padding:
                            const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              AppTheme.primary,
                              AppTheme.primaryDark
                            ],
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Center(
                          child: Text(
                            'Next Task →',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    /// VIEW ALL TASKS
                    GestureDetector(
                      onTap: backWithRefresh,
                      child: Container(
                        width: double.infinity,
                        padding:
                            const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppTheme.borderColor,
                            width: 1.5,
                          ),
                        ),
                        child: const Center(
                          child: Text(
                            'View All Tasks',
                            style: TextStyle(
                              color: AppTheme.textColor,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}