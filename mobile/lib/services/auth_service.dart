import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/api_config.dart';

class AuthService extends ChangeNotifier {
  final _storage = const FlutterSecureStorage();

  String? accessToken;
  String? refreshToken;
  String? username;
  String? role;
  bool isLoading = false;
  String? errorMessage;

  bool get isLoggedIn => accessToken != null;

  Future<bool> login(String usernameInput, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': usernameInput, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        accessToken = data['accessToken'];
        refreshToken = data['refreshToken'];
        username = data['username'];
        role = data['role'];

        await _storage.write(key: 'accessToken', value: accessToken);
        await _storage.write(key: 'refreshToken', value: refreshToken);
        await _storage.write(key: 'username', value: username);
        await _storage.write(key: 'role', value: role);

        isLoading = false;
        notifyListeners();
        return true;
      } else {
        final data = jsonDecode(response.body);
        errorMessage = data['message'] ?? 'Invalid username or password';
        isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      errorMessage = 'Could not reach the server. Check your connection.';
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    accessToken = null;
    refreshToken = null;
    username = null;
    role = null;
    await _storage.deleteAll();
    notifyListeners();
  }
}