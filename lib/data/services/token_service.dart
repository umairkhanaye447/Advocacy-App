import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'dart:async';

class TokenService {
  static const String _tokenKey = 'auth_token';
  static final TokenService _instance = TokenService._internal();
  SharedPreferences? _prefs;
  bool _isInitialized = false;
  String? _inMemoryToken; // Fallback storage

  factory TokenService() {
    return _instance;
  }

  TokenService._internal();

  Future<void> init() async {
    if (_isInitialized) return;

    try {
      _prefs = await SharedPreferences.getInstance();
      _isInitialized = true;
      debugPrint('TokenService initialized successfully');
    } catch (e) {
      debugPrint('Error initializing TokenService: $e');
      // Continue without SharedPreferences
      _isInitialized = true;
    }
  }

  Future<void> saveToken(String token) async {
    try {
      _inMemoryToken = token; // Always store in memory as fallback

      if (_prefs != null) {
        await _prefs!.setString(_tokenKey, token);
        debugPrint('Token saved successfully');
      }
    } catch (e) {
      debugPrint('Error saving token: $e');
      // Token is still saved in memory
    }
  }

  String? getToken() {
    try {
      if (_prefs != null) {
        return _prefs!.getString(_tokenKey) ?? _inMemoryToken;
      }
      return _inMemoryToken;
    } catch (e) {
      debugPrint('Error getting token: $e');
      return _inMemoryToken;
    }
  }

  Future<void> removeToken() async {
    try {
      _inMemoryToken = null;

      if (_prefs != null) {
        await _prefs!.remove(_tokenKey);
        debugPrint('Token removed successfully');
      }
    } catch (e) {
      debugPrint('Error removing token: $e');
    }
  }

  bool hasToken() {
    try {
      if (_prefs != null) {
        return _prefs!.containsKey(_tokenKey) || _inMemoryToken != null;
      }
      return _inMemoryToken != null;
    } catch (e) {
      debugPrint('Error checking token: $e');
      return _inMemoryToken != null;
    }
  }
}
