import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider with ChangeNotifier {
  bool _isAuth = false;
  String _userName = '';
  String _userEmail = '';

  bool get isAuth => _isAuth;
  String get userName => _userName;
  String get userEmail => _userEmail;

  AuthProvider() {
    tryAutoLogin();
  }

  Future<void> login(String email, String password) async {
    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    if (email.isEmpty || password.isEmpty) {
      throw Exception('Please fill all fields');
    }

    _isAuth = true;
    _userName = email.split('@')[0];
    _userEmail = email;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isAuth', true);
    await prefs.setString('userName', _userName);
    await prefs.setString('userEmail', _userEmail);

    notifyListeners();
  }

  Future<void> logout() async {
    _isAuth = false;
    _userName = '';
    _userEmail = '';

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    notifyListeners();
  }

  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('isAuth')) return;

    _isAuth = prefs.getBool('isAuth') ?? false;
    _userName = prefs.getString('userName') ?? '';
    _userEmail = prefs.getString('userEmail') ?? '';

    notifyListeners();
  }
}
