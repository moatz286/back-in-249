import 'dart:convert';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static Future<String> getAppCheckToken() async {
    try {
      final token = await FirebaseAppCheck.instance.getToken();
      return token ?? '';
    } catch (e) {
      return '';
    }
  }

  static Future<http.Response> callProtectedApi(
    String url, {
    Map<String, dynamic>? body,
  }) async {
    final token = await getAppCheckToken();
    
    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
        'X-Firebase-AppCheck': token,
      },
      body: body != null ? json.encode(body) : null,
    );
    
    if (response.statusCode == 401) {
      // Token might be expired, refresh it
      final newToken = await getAppCheckToken();
      return await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'X-Firebase-AppCheck': newToken,
        },
        body: body != null ? json.encode(body) : null,
      );
    }
    
    return response;
  }
}