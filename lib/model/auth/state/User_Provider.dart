import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:testdemo/share/type/model/User_Model.dart';

class UserProvider extends ChangeNotifier {
  String? _accessToken;
  String? _refreshToken;
  UserModel? _user;

  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;
  UserModel? get user => _user;

  bool get isLoggedIn => _accessToken != null && _user != null;

  void setAuthData({
    required String accessToken,
    required String refreshToken,
    required UserModel user,
  }) {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    _user = user;
    notifyListeners();
  }

  void setUser(UserModel newUser) {
    _user = newUser;
    notifyListeners();
  }

  Future<void> clearAuthData() async {
    final prefs = await SharedPreferences.getInstance();
    _accessToken = null;
    _refreshToken = null;
    _user = null;
    await prefs.clear();
    notifyListeners();
  }

  Future<void> loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString('user');
    if (userData != null) {
      final data = jsonDecode(userData);
      _accessToken = data['accessToken'];
      notifyListeners();
    }
  }
}
