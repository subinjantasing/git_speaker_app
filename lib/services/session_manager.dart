import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Holds the PHP session id (the backend's auth mechanism, sent back as an
/// X-Session-Id header rather than relying on cookies — see api_client.dart
/// for why) and the last-known staff profile. Persisted with
/// SharedPreferences so the user stays logged in across app restarts.
class SessionManager {
  SessionManager._();
  static final SessionManager instance = SessionManager._();

  static const _sessionIdKey = 'session_id';
  static const _staffKey = 'staff_info';

  String? _sessionId;
  Map<String, dynamic>? _staff;

  String? get sessionId => _sessionId;
  Map<String, dynamic>? get staff => _staff;
  bool get isLoggedIn => _sessionId != null && _sessionId!.isNotEmpty;

  /// Call once at app startup before doing anything else.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _sessionId = prefs.getString(_sessionIdKey);
    final staffJson = prefs.getString(_staffKey);
    _staff = staffJson != null
        ? jsonDecode(staffJson) as Map<String, dynamic>
        : null;
  }

  Future<void> saveSessionId(String sessionId) async {
    if (sessionId.isEmpty) return;
    _sessionId = sessionId;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionIdKey, sessionId);
  }

  Future<void> saveStaff(Map<String, dynamic> staff) async {
    _staff = staff;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_staffKey, jsonEncode(staff));
  }

  Future<void> clear() async {
    _sessionId = null;
    _staff = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionIdKey);
    await prefs.remove(_staffKey);
  }
}
