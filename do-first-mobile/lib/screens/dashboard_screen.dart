import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../theme/app_theme.dart';
import '../models/task.dart';
import '../core/services/session_service.dart';
import '../core/services/auth_service.dart';

import 'focus_screen.dart';
import 'task_list_screen.dart';
import 'profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  
  final GlobalKey<TaskListScreenState> _taskListKey = GlobalKey();

  void _navigateToTasks() {
    setState(() {
      _currentIndex = 1;
    });

    _taskListKey.currentState?.fetchTasks();
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> _screens = [
      _DashboardBody(onViewAll: _navigateToTasks),
      TaskListScreen(key: _taskListKey), 
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppTheme.borderColor)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                _NavItem(
                  icon: Icons.home_rounded,
                  label: 'Focus',
                  isActive: _currentIndex == 0,
                  onTap: () => setState(() => _currentIndex = 0),
                ),
                _NavItem(
                  icon: Icons.check_circle_rounded,
                  label: 'Tasks',
                  isActive: _currentIndex == 1,
                  onTap: () {
                    setState(() => _currentIndex = 1);

                    _taskListKey.currentState?.fetchTasks();
                  },
                ),
                _NavItem(
                  icon: Icons.person_rounded,
                  label: 'Profile',
                  isActive: _currentIndex == 2,
                  onTap: () => setState(() => _currentIndex = 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------- DASHBOARD BODY ----------------------
class _DashboardBody extends StatefulWidget {
  final VoidCallback onViewAll;
  const _DashboardBody({super.key, required this.onViewAll});

  @override
  State<_DashboardBody> createState() => _DashboardBodyState();
}

class _DashboardBodyState extends State<_DashboardBody> {
  Map<String, dynamic>? dashboard;
  String? username;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    refreshData();
  }

  Future<void> refreshData() async {
    setState(() => isLoading = true);
    await Future.wait([loadDashboard(), loadUserInfo()]);
    if (mounted) setState(() => isLoading = false);
  }

  Future<void> loadUserInfo() async {
    try {
      final userInfo = await AuthService.getMe();
      if (mounted) {
        setState(() {
          username = userInfo['user']?['full_name'] ?? 'User';
        });
      }
    } catch (e) {
      if (mounted) setState(() => username = 'User');
    }
  }

  Future<void> loadDashboard() async {
    try {
      final token = await SessionService.getToken();
      final response = await http.get(
        Uri.parse("http://localhost:3000/api/v1/dashboard"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            dashboard = data;
          });
        }
      }
    } catch (e) {
      debugPrint("ERROR DASHBOARD: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Ambil data progress harian
    final todayTasks = dashboard?["daily_progress"]?["total_today"] ?? 0;
    
    // Logic Highest Priority
    final highest = dashboard?["highest_priority"];
    final bool hasHighest = highest != null && highest["id"] != null;
    final String highestTitle = highest?["title"] ?? "No Task Available";
    final String highestScore = (highest?["score"] ?? 0).toString();

    // Logic Up Next (Mendukung list tugas)
    final upNextData = dashboard?["up_next"];
    List<dynamic> upNextList = [];
    if (upNextData is List) {
      upNextList = upNextData;
    } else if (upNextData is Map) {
      upNextList = [upNextData];
    }

    return Column(
      children: [
        // --- HEADER GRADIENT ---
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppTheme.primary, Color(0xFF8B7CF8)],
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(28),
              bottomRight: Radius.circular(28),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('DoFirst',
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Colors.white)),
                      CircleAvatar(
                          backgroundColor: Colors.white24,
                          child: Text('👩', style: TextStyle(fontSize: 18))),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(20)),
                    child: const Text('WELCOME BACK',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            letterSpacing: 0.5)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Welcome ,\n${username ?? 'User'}',
                    style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.2),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(20)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('$todayTasks',
                            style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Colors.white)),
                        const SizedBox(width: 8),
                        const Text('tasks today',
                            style: TextStyle(fontSize: 12, color: Colors.white70)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // --- MAIN BODY ---
        Expanded(
          child: RefreshIndicator(
            onRefresh: refreshData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  // HIGHEST PRIORITY CARD
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                              color: AppTheme.primary.withOpacity(0.12),
                              blurRadius: 20,
                              offset: const Offset(0, 4))
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(colors: [
                                          Color(0xFFFF4757),
                                          Color(0xFFFF6B81)
                                        ]),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: const Text('🔴 HIGHEST PRIORITY',
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700)),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(highestTitle,
                                        style: const TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w700,
                                            color: AppTheme.textColor)),
                                    const SizedBox(height: 4),
                                    const Text('📅 Today, 5 PM',
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.textMuted)),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(highestScore,
                                      style: const TextStyle(
                                          fontSize: 32,
                                          fontWeight: FontWeight.w800,
                                          color: AppTheme.primary)),
                                  const Text('score',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: AppTheme.textMuted)),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          // START NOW BUTTON
                          GestureDetector(
                            onTap: hasHighest
                                ? () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => FocusScreen(
                                            task: Task.fromJson(highest))))
                                : null,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: hasHighest
                                      ? [AppTheme.primary, AppTheme.primaryDark]
                                      : [Colors.grey, Colors.grey],
                                ),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Center(
                                  child: Text('Start Now →',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700))),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // UP NEXT SECTION
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Up Next',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textColor)),
                        GestureDetector(
                          onTap: widget.onViewAll, // Pindah ke tab Task List
                          child: const Text('View All',
                              style: TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.primary,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ),

                  // Menampilkan list tugas Up Next (Maksimal 3)
                  if (upNextList.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24),
                      child: Text("No upcoming tasks",
                          style: TextStyle(color: AppTheme.textMuted)),
                    )
                  else
                    ...upNextList.take(3).map((item) => _UpNextItem(
                          title: item["title"] ?? "-",
                          date: item["deadline"] ?? "-",
                          dotColor: AppTheme.primary,
                          score: (item["score"] ?? 0).toString(),
                        )),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}


class _Tag extends StatelessWidget {
  final String label;
  final Color color, textColor;
  const _Tag({required this.label, required this.color, required this.textColor});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
        child: Text(label,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: textColor)),
      );
}

class _UpNextItem extends StatelessWidget {
  final String title, date, score;
  final Color dotColor;

  const _UpNextItem({
    required this.title,
    required this.date,
    required this.dotColor,
    required this.score,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        child: Row(children: [
          Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textColor)),
              const SizedBox(height: 2),
              Text(date,
                  style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
            ]),
          ),
          Text(score,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary)),
        ]),
      );
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon,
                color: isActive ? AppTheme.primary : AppTheme.textMuted,
                size: 24),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isActive ? AppTheme.primary : AppTheme.textMuted)),
          ]),
        ),
      );
}