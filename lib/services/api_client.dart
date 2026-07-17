import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import 'session_manager.dart';

/// Thrown for any non-success response from the API (network errors,
/// 4xx/5xx status codes, or `{"success": false, ...}` bodies).
class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException(this.message, this.statusCode);

  @override
  String toString() => message;
}

/// How long a single request is allowed to hang before we give up and
/// surface a clear error, instead of leaving the UI looking frozen with
/// no feedback if the server or network stalls.
const _requestTimeout = Duration(seconds: 15);

/// Thin wrapper around package:http that:
///  - builds URLs against [AppConfig.baseUrl]
///  - attaches the stored session id as an X-Session-Id header on every request
///  - times out instead of hanging indefinitely on a stalled connection
///  - decodes JSON and turns `{success: false}` / 4xx / 5xx into [ApiException]
class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final cleanPath = path.startsWith('/') ? path : '/$path';
    final stringQuery = query?.map((key, value) => MapEntry(key, '$value'));
    return Uri.parse('${AppConfig.baseUrl}$cleanPath')
        .replace(queryParameters: stringQuery);
  }

  Map<String, String> _headers({bool json = true}) {
    final headers = <String, String>{};
    if (json) headers['Content-Type'] = 'application/json';
    final sessionId = SessionManager.instance.sessionId;
    if (sessionId != null) headers['X-Session-Id'] = sessionId;
    return headers;
  }

  Never _throwTimeout() {
    throw ApiException(
      'The request timed out. Check that the server is running and reachable at ${AppConfig.baseUrl}.',
      408,
    );
  }

  Map<String, dynamic> _decode(http.Response response) {
    Map<String, dynamic> body;
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Unexpected JSON shape');
      }
      body = decoded;
    } catch (_) {
      throw ApiException(
        'Unexpected response from server (status ${response.statusCode}).',
        response.statusCode,
      );
    }

    if (response.statusCode >= 400 || body['success'] == false) {
      throw ApiException(
        body['message']?.toString() ?? 'Request failed.',
        response.statusCode,
      );
    }

    return body;
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    final response = await http
        .get(_uri(path, query), headers: _headers(json: false))
        .timeout(_requestTimeout, onTimeout: _throwTimeout);
    return _decode(response);
  }

  Future<Map<String, dynamic>> postJson(
    String path,
    Map<String, dynamic> data,
  ) async {
    final response = await http
        .post(
          _uri(path),
          headers: _headers(),
          body: jsonEncode(data),
        )
        .timeout(_requestTimeout, onTimeout: _throwTimeout);
    return _decode(response);
  }

  Future<Map<String, dynamic>> putJson(
    String path,
    Map<String, dynamic> data, {
    Map<String, dynamic>? query,
  }) async {
    final response = await http
        .put(
          _uri(path, query),
          headers: _headers(),
          body: jsonEncode(data),
        )
        .timeout(_requestTimeout, onTimeout: _throwTimeout);
    return _decode(response);
  }

  Future<Map<String, dynamic>> delete(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    final response = await http
        .delete(_uri(path, query), headers: _headers(json: false))
        .timeout(_requestTimeout, onTimeout: _throwTimeout);
    return _decode(response);
  }

  /// For endpoints that read multipart/form-data ($_POST + $_FILES on the
  /// PHP side) — used for image/attachment uploads.
  Future<Map<String, dynamic>> postMultipart(
    String path, {
    Map<String, String>? fields,
    List<http.MultipartFile> files = const [],
  }) async {
    final request = http.MultipartRequest('POST', _uri(path));
    final sessionId = SessionManager.instance.sessionId;
    if (sessionId != null) request.headers['X-Session-Id'] = sessionId;
    if (fields != null) request.fields.addAll(fields);
    request.files.addAll(files);

    final streamed =
        await request.send().timeout(_requestTimeout, onTimeout: _throwTimeout);
    final response = await http.Response.fromStream(streamed);
    return _decode(response);
  }
}
