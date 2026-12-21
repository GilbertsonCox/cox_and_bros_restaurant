import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  // URL de base de ton backend Node.js
  static const String baseUrl = 'https://api.coxandbros.tg';

  // Stockage sécurisé unique (Keychain iOS / KeyStore Android)
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  // =========================================================
  // GESTION DES TOKENS
  // =========================================================
  static Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: 'access_token', value: accessToken);
    await _storage.write(key: 'refresh_token', value: refreshToken);
  }

  static Future<String?> getAccessToken() => _storage.read(key: 'access_token');

  static Future<String?> getRefreshToken() =>
      _storage.read(key: 'refresh_token');

  static Future<void> clearTokens() async {
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'refresh_token');
  }

  // =========================================================
  // INSCRIPTION
  // =========================================================
  static Future<Map<String, dynamic>> register({
    required String fullName,
    required String phone,
    required String email,
    required String password,
    required String captchaToken,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'fullName': fullName,
        'phone': phone,
        'email': email,
        'password': password,
        'captchaToken': captchaToken,
      }),
    );

    Map<String, dynamic> data = {};
    try {
      data = jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      data = {'error': 'Réponse serveur invalide'};
    }

    if (res.statusCode == 201 || res.statusCode == 200) {
      await saveTokens(
        accessToken: data['accessToken'] as String,
        refreshToken: data['refreshToken'] as String,
      );
      return data;
    }

    throw Exception(data['error'] ?? 'Inscription échouée (${res.statusCode})');
  }

  // =========================================================
  // CONNEXION (sur le même modèle que register)
  // =========================================================
  static Future<Map<String, dynamic>> login({
    required String phone,
    required String password,
    required String captchaToken,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'phone': phone,
        'password': password,
        'captchaToken': captchaToken,
      }),
    );

    Map<String, dynamic> data = {};
    try {
      data = jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      data = {'error': 'Réponse serveur invalide'};
    }

    if (res.statusCode == 200) {
      await saveTokens(
        accessToken: data['accessToken'] as String,
        refreshToken: data['refreshToken'] as String,
      );
      return data;
    }

    throw Exception(data['error'] ?? 'Connexion échouée (${res.statusCode})');
  }

  // =========================================================
  // DÉCONNEXION
  // =========================================================
  static Future<void> logout() async {
    await clearTokens();
  }

  // =========================================================
  // EN-TÊTES AUTHENTIFIÉS (pour les appels suivants)
  // =========================================================
  static Future<Map<String, String>> authHeaders() async {
    final token = await getAccessToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }
}
