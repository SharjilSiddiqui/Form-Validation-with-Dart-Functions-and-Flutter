import 'dart:convert';

import 'package:http/http.dart' as http;

class ValidationService {
  static const String endpoint = "https://asdcftest.azurewebsites.net/";

  Future<Map<String, dynamic>> validate({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse(endpoint),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"name": name, "email": email, "password": password}),
    );

    return jsonDecode(response.body);
  }
}
