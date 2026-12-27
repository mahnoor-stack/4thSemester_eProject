// A tiny helper so every provider talks to PHP the same way.
//   ApiService.get('order_fetch.php', {'uid': '123'})
//   ApiService.post('place_order.php', {...})
// It ALWAYS returns a Map. If something goes wrong (no internet, server off)
// it returns {'success': false, 'message': '...'} instead of crashing the app.
import 'dart:convert';
import 'package:bookstore/config/api_config.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static const _timeout = Duration(seconds: 15);

  static Future<Map<String, dynamic>> get(
    String file, [
    Map<String, String>? params,
  ]) async {
    try {
      final uri = Uri.parse(
        '${ApiConfig.api}/$file',
      ).replace(queryParameters: params);
      final res = await http.get(uri).timeout(_timeout);
      return _decode(res);
    } catch (e) {
      debugPrint('API GET $file failed: $e');
      return {
        'success': false,
        'message': 'Cannot reach the server. Check your connection.',
      };
    }
  }

  static Future<Map<String, dynamic>> post(
    String file,
    Map<String, dynamic> body,
  ) async {
    try {
      final res = await http
          .post(
            Uri.parse('${ApiConfig.api}/$file'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(_timeout);
      return _decode(res);
    } catch (e) {
      debugPrint('API POST $file failed: $e');
      return {
        'success': false,
        'message': 'Cannot reach the server. Check your connection.',
      };
    }
  }

  static Map<String, dynamic> _decode(http.Response res) {
    try {
      final data = jsonDecode(res.body);
      if (data is Map<String, dynamic>) return data;
      return {'success': false, 'message': 'Unexpected server reply.'};
    } catch (_) {
      return {'success': false, 'message': 'Server error (${res.statusCode}).'};
    }
  }
}
