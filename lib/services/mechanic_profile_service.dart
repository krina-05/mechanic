import 'dart:convert';
import 'package:http/http.dart' as http;

class MechanicProfileService {
  static const String baseUrl = "http://192.168.1.6:3000/api/mechanic";

  static Future<Map<String, dynamic>> getProfile(String mechanicId) async {
    final response = await http.get(
      Uri.parse("$baseUrl/profile/$mechanicId"),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data["status"] == true) {
      return data["data"];
    } else {
      throw Exception(data["message"] ?? "Failed to load mechanic profile");
    }
  }

  static Future<bool> updateProfile({
    required String mechanicId,
    required String name,
    required String phoneNo,
    required String userEmail,
    required String aadhaarNumber,
  }) async {
    final response = await http.put(
      Uri.parse("$baseUrl/profile/$mechanicId"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "name": name,
        "phoneNo": phoneNo,
        "userEmail": userEmail,
        "aadhaarNumber": aadhaarNumber,
      }),
    );

    final data = jsonDecode(response.body);

    return response.statusCode == 200 && data["status"] == true;
  }
}