import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/staff.dart';
import 'api_client.dart';

class ProfileService {
  final _api = ApiClient.instance;

  Future<Staff> getProfile() async {
    final body = await _api.get('/api/profile.php');
    return Staff.fromJson(body['profile'] as Map<String, dynamic>);
  }

  /// Text-only fields go through PUT as JSON. Leave a field null/empty to
  /// keep its current value (mirrors profile.php's partial-update logic).
  Future<void> updateProfile({
    String? firstName,
    String? lastName,
    String? password,
  }) async {
    final data = <String, dynamic>{};
    if (firstName != null && firstName.isNotEmpty) data['firstName'] = firstName;
    if (lastName != null && lastName.isNotEmpty) data['lastName'] = lastName;
    if (password != null && password.isNotEmpty) data['password'] = password;
    if (data.isEmpty) return;
    await _api.putJson('/api/profile.php', data);
  }

  /// Image uploads must be POST + multipart (profile.php can't parse
  /// multipart bodies on PUT — that's a PHP limitation, not ours).
  Future<String> uploadProfileImage(File imageFile) async {
    final body = await _api.postMultipart(
      '/api/profile.php',
      files: [await http.MultipartFile.fromPath('image', imageFile.path)],
    );
    return body['imageFilePath']?.toString() ?? '';
  }
}
