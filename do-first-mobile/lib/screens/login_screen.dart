import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/services/auth_service.dart';
import '../theme/app_theme.dart';
import 'register_screen.dart';
import 'dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;
  bool obscure = true;

  /// ✅ LOGIN EMAIL
  Future<void> signIn() async {
    setState(() => isLoading = true);

    try {
      await AuthService.login(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const DashboardScreen()),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }

    setState(() => isLoading = false);
  }

  /// ✅ GOOGLE LOGIN (SUPABASE)
  Future<void> signInWithGoogle() async {
    try {
      await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.google,
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0EEFF),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const SizedBox(height: 32),
              const Text('DoFirst',
                  style: TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primary)),
              const SizedBox(height: 8),
              const Text('Welcome back',
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textColor)),
              const SizedBox(height: 4),
              const Text('Your automated priority assistant',
                  style:
                      TextStyle(fontSize: 13, color: AppTheme.textMuted)),
              const SizedBox(height: 36),

              /// EMAIL
              Container(
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppTheme.borderColor, width: 1.5)),
                child: TextField(
                  controller: emailController,
                  decoration: const InputDecoration(
                      hintText: 'name@company.com',
                      hintStyle:
                          TextStyle(color: Color(0xFFB2BEC3)),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14)),
                ),
              ),
              const SizedBox(height: 12),

              /// PASSWORD
              Container(
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppTheme.borderColor, width: 1.5)),
                child: TextField(
                  controller: passwordController,
                  obscureText: obscure,
                  decoration: InputDecoration(
                    hintText: '••••••••',
                    hintStyle:
                        const TextStyle(color: Color(0xFFB2BEC3)),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    suffixIcon: GestureDetector(
                      onTap: () =>
                          setState(() => obscure = !obscure),
                      child: Icon(
                        obscure
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: AppTheme.textMuted,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 4),
              const Align(
                  alignment: Alignment.centerRight,
                  child: Text('Forgot Password?',
                      style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w600))),
              const SizedBox(height: 16),

              /// SIGN IN EMAIL
              GestureDetector(
                onTap: signIn,
                child: Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [
                      AppTheme.primary,
                      AppTheme.primaryDark
                    ]),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                          color: AppTheme.primary
                              .withValues(alpha: 0.35),
                          blurRadius: 20,
                          offset: const Offset(0, 6))
                    ],
                  ),
                  child: Center(
                      child: Text(
                          isLoading
                              ? 'Loading...'
                              : 'Sign in with Email',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700))),
                ),
              ),

              const SizedBox(height: 18),

              Row(children: [
                Expanded(child: Divider(color: AppTheme.borderColor)),
                const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('or',
                        style: TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 13))),
                Expanded(child: Divider(color: AppTheme.borderColor)),
              ]),

              const SizedBox(height: 18),

              /// GOOGLE LOGIN
              GestureDetector(
                onTap: signInWithGoogle,
                child: Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: AppTheme.borderColor,
                          width: 1.5)),
                  child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('G',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF4285F4))),
                        SizedBox(width: 10),
                        Text('Continue with Google',
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textColor)),
                      ]),
                ),
              ),

              const SizedBox(height: 20),

              GestureDetector(
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const RegisterScreen())),
                child: RichText(
                    text: const TextSpan(
                  text: 'New to DoFirst? ',
                  style:
                      TextStyle(fontSize: 13, color: AppTheme.textMuted),
                  children: [
                    TextSpan(
                        text: 'Create an account',
                        style: TextStyle(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w700))
                  ],
                )),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}