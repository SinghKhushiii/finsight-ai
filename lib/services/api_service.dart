import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

class ApiFailure implements Exception {
  const ApiFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

class ApiService {
  const ApiService(this.baseUrl);

  final String baseUrl;

  Uri uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$baseUrl$path').replace(queryParameters: query);

  Future<Map<String, dynamic>> getJson(String path,
      [Map<String, String>? query]) async {
    try {
      final response = await http.get(uri(path, query));
      return _mapResponse(response);
    } catch (error) {
      if (error is ApiFailure) rethrow;
      throw ApiFailure(_networkMessage(error));
    }
  }

  Future<Map<String, dynamic>> postJson(String path,
      [Map<String, dynamic>? body]) async {
    try {
      final response = await http.post(
        uri(path),
        headers: body == null ? null : {'Content-Type': 'application/json'},
        body: body == null ? null : jsonEncode(body),
      );
      return _mapResponse(response);
    } catch (error) {
      if (error is ApiFailure) rethrow;
      throw ApiFailure(_networkMessage(error));
    }
  }

  // Multipart upload is the live frontend-backend integration boundary.
  Future<Map<String, dynamic>> uploadFile(PlatformFile file) async {
    final bytes = file.bytes;
    if (bytes == null) {
      throw const ApiFailure('Selected file bytes could not be read.');
    }
    try {
      final request = http.MultipartRequest('POST', uri('/upload'))
        ..files.add(
            http.MultipartFile.fromBytes('file', bytes, filename: file.name));
      final streamed = await request.send();
      return _mapResponse(await http.Response.fromStream(streamed));
    } catch (error) {
      if (error is ApiFailure) rethrow;
      throw ApiFailure(_networkMessage(error));
    }
  }

  Future<Uint8List> getBytes(String path) async {
    try {
      final response = await http.get(uri(path));
      if (response.statusCode >= 400) {
        _throwResponse(response);
      }
      return response.bodyBytes;
    } catch (error) {
      if (error is ApiFailure) rethrow;
      throw ApiFailure(_networkMessage(error));
    }
  }

  Map<String, dynamic> _mapResponse(http.Response response) {
    if (response.statusCode >= 400) {
      _throwResponse(response);
    }
    return Map<String, dynamic>.from(jsonDecode(response.body) as Map);
  }

  Never _throwResponse(http.Response response) {
    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final detail = body['detail'];
      if (detail is Map) throw ApiFailure('${detail['message'] ?? detail}');
      throw ApiFailure(
          '${detail ?? 'Request failed with ${response.statusCode}.'}');
    } catch (error) {
      if (error is ApiFailure) rethrow;
      throw ApiFailure('Request failed with status ${response.statusCode}.');
    }
  }

  String _networkMessage(Object error) =>
      'Backend request failed. Confirm FastAPI is running at $baseUrl. $error';
}
