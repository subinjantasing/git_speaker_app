import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/announcement.dart';
import 'api_client.dart';

class AnnounceService {
  final _api = ApiClient.instance;

  Future<List<Announcement>> list({
    int page = 1,
    int perPage = 20,
    int? status,
    String? keyword,
  }) async {
    final query = <String, dynamic>{'page': page, 'perPage': perPage};
    if (status != null) query['status'] = status;
    if (keyword != null && keyword.isNotEmpty) query['keyword'] = keyword;

    final body = await _api.get('/api/announce.php', query: query);
    final items = body['announces'] as List<dynamic>? ?? [];
    return items
        .map((e) => Announcement.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Announcement> detail(int id) async {
    final body = await _api.get('/api/announce.php', query: {'id': id});
    return Announcement.fromJson(body['announce'] as Map<String, dynamic>);
  }

  Future<int> create({
    required String title,
    required String contents,
    List<File> attachments = const [],
  }) async {
    final files = <http.MultipartFile>[];
    for (final file in attachments) {
      files.add(await http.MultipartFile.fromPath('attachments[]', file.path));
    }
    final body = await _api.postMultipart(
      '/api/announce.php',
      fields: {'announceTitle': title, 'announceContents': contents},
      files: files,
    );
    return int.tryParse(body['announceId']?.toString() ?? '') ?? 0;
  }

  /// Text/status updates only — attachments can't be changed on an existing
  /// announcement via PUT (same PHP multipart-on-PUT limitation as profile
  /// image updates).
  Future<void> update(
    int id, {
    String? title,
    String? contents,
    int? statusId,
  }) async {
    final data = <String, dynamic>{};
    if (title != null && title.isNotEmpty) data['announceTitle'] = title;
    if (contents != null && contents.isNotEmpty) {
      data['announceContents'] = contents;
    }
    if (statusId != null) data['announceStatusId'] = statusId;
    if (data.isEmpty) return;
    await _api.putJson('/api/announce.php', data, query: {'id': id});
  }

  /// Soft-delete: sets announceStatusId = 0 server-side.
  Future<void> delete(int id) async {
    await _api.delete('/api/announce.php', query: {'id': id});
  }
}
