import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../core/services/auth_service.dart'; // 🔥 TAMBAH
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String name = "User";
  String email = "-";

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    try {
      final data = await AuthService.getMe();

      setState(() {
        name = data['user']?['full_name'] ?? "User";
        email = data['user']?['email'] ?? "-";
      });
    } catch (e) {
      // biarin default aja kalau error
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgColor,
      body: Column(
        children: [
          /// HEADER (UNGU) - TETAP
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
                child: Column(children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('DoFirst',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.white)),
                      Icon(Icons.settings_rounded,
                          color: Colors.white, size: 22),
                    ],
                  ),
                  const SizedBox(height: 20),

                  /// ✅ USER INFO (DINAMIS TANPA UBAH UI)
                  Row(children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: Colors.white54, width: 3),
                      ),
                      child: const Center(
                          child:
                              Text('👩', style: TextStyle(fontSize: 28))),
                    ),
                    const SizedBox(width: 16),
                    Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, // 🔥 DINAMIS
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white)),
                          const SizedBox(height: 3),
                          Text(email, // 🔥 DINAMIS
                              style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.white70)),
                          const SizedBox(height: 8),
                          Row(children: [
                            _Badge(label: 'STUDENT', bg: Colors.white24),
                            const SizedBox(width: 6),
                            const _Badge(
                              label: 'BETA TESTER',
                              bg: Color(0x4DFDCB6E),
                              textColor: AppTheme.accentYellow,
                            ),
                          ]),
                        ]),
                  ]),
                ]),
              ),
            ),
          ),

          /// ❌ SEMUA DI BAWAH DIKOMEN (TETAP)
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                children: [

                  /*
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                    child: Row(children: [
                      Expanded(child: _StatCard(number: '42', label: 'Tasks Done', color: AppTheme.primary)),
                      const SizedBox(width: 12),
                      Expanded(child: _StatCard(number: '7 🔥', label: 'Day Streak', color: AppTheme.danger)),
                    ]),
                  ),

                  const SizedBox(height: 16),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(children: [
                      _MetricCard(icon: '✅', iconBg: const Color(0xFFD5F5EE), title: 'Tasks Done', subtitle: 'This week', value: '42', unit: 'tasks', trailing: _StreakDots()),
                      const SizedBox(height: 10),
                      _MetricCard(icon: '🔥', iconBg: const Color(0xFFFFF0E5), title: 'Streak', subtitle: 'Keep it up!', value: '7', unit: 'days', valueColor: AppTheme.danger),
                      const SizedBox(height: 10),
                      _MetricCard(icon: '⏱', iconBg: const Color(0xFFE8F4FF), title: 'Avg Focus', subtitle: 'Daily avg', value: '3.5h', unit: 'per day', valueColor: const Color(0xFF0984E3)),
                    ]),
                  ),

                  const SizedBox(height: 20),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('SETTINGS & ACCOUNT'),
                        const SizedBox(height: 10),
                        Container(
                          child: Column(children: [
                            _SettingsRow(icon: '📅', iconBg: const Color(0xFFD5F5EE), label: 'Google Sync', trailing: _ToggleOn()),
                            _RowDiv(),
                            _SettingsRow(icon: '🔔', iconBg: const Color(0xFFFEF3D7), label: 'Notifications'),
                            _RowDiv(),
                            _SettingsRow(icon: '👤', iconBg: const Color(0xFFEDE9FF), label: 'Account Settings'),
                            _RowDiv(),
                            _SettingsRow(icon: '❓', iconBg: const Color(0xFFE8F4FF), label: 'Help & Support'),
                          ]),
                        ),
                      ],
                    ),
                  ),
                  */

                  const SizedBox(height: 20),

                  /// ✅ LOGOUT (TETAP)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: GestureDetector(
                      onTap: () => Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const LoginScreen()),
                        (r) => false,
                      ),
                      child: Container(
                        width: double.infinity,
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE5E8),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Center(
                          child: Text('LOG OUT ACCOUNT',
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.danger,
                                  letterSpacing: 0.5)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ✅ Badge tetap (dipakai di header)
class _Badge extends StatelessWidget {
  final String label;
  final Color bg;
  final Color textColor;

  const _Badge({
    required this.label,
    required this.bg,
    this.textColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
            color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(label,
            style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: textColor)),
      );
}