import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'session_service.dart';

class AuthService {
  static const String baseUrl = "http://localhost:3000/api/v1";

  static final supabase = Supabase.instance.client;

  /// REGISTER
  static Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String name,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/auth/register"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "email": email,
        "password": password,
        "name": name,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(data["error"] ?? "Register gagal");
    }

    return data;
  }

  /// LOGIN
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/auth/login"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "email": email,
        "password": password,
      }),
    );

    final data = jsonDecode(response.body);

    print("LOGIN RESPONSE: $data");

    if (response.statusCode != 200) {
      throw Exception(data["error"] ?? "Login gagal");
    }

    final token = data["access_token"];

    if (token == null) {
      throw Exception("Token tidak ditemukan dari backend");
    }

    await SessionService.saveToken(token);

    return data;
  }

  static Future<void> signInWithGoogle() async {
    await supabase.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: 'io.supabase.flutter://login-callback/',
    );
  }

  static Future<Map<String, dynamic>> getMe() async {
    try {
      final token = await SessionService.getToken();

      if (token == null) {
        throw Exception("Token kosong, user belum login");
      }

      final response = await http.get(
        Uri.parse("$baseUrl/auth/me"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      final data = jsonDecode(response.body);

      print("ME RESPONSE: $data");

      if (response.statusCode != 200) {
        throw Exception(data["error"] ?? "Failed to fetch user info");
      }

      return data;

    } catch (e) {
      print("ERROR GETTING USER INFO: $e");
      rethrow;
    }
  }
}