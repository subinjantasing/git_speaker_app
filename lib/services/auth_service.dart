import '../models/staff.dart';
import 'api_client.dart';
import 'session_manager.dart';

class AuthService {
  final _api = ApiClient.instance;

  Future<Staff> login(String phone, String password) async {
    final body = await _api.postJson('/api/login.php', {
      'phone': phone,
      'password': password,
    });
    final sessionId = body['sessionId']?.toString();
    if (sessionId == null || sessionId.isEmpty) {
      throw ApiException('Login succeeded but no session id was returned.', 500);
    }
    await SessionManager.instance.saveSessionId(sessionId);
    final staff = Staff.fromJson(body['staff'] as Map<String, dynamic>);
    await SessionManager.instance.saveStaff(staff.toJson());
    return staff;
  }

  Future<void> logout() async {
    try {
      await _api.postJson('/api/logout.php', {});
    } finally {
      // Always clear locally, even if the network call fails, so the user
      // isn't stuck "logged in" on the device with a dead session.
      await SessionManager.instance.clear();
    }
  }

  /// Confirms the stored session id still represents a valid, active session.
  Future<bool> checkSession() async {
    try {
      final body = await _api.get('/api/session_check.php');
      return body['loggedIn'] == true;
    } catch (_) {
      return false;
    }
  }
}
