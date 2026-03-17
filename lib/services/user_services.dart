import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class UserService {
  static const String baseUrl = "http://192.168.1.6:3000/api/user";
  static const String mechanicBaseUrl = "http://192.168.1.6:3000/api/mechanic";

  // ==========================
  // REGISTER USER / MECHANIC
  // ==========================
  static Future<bool> registerUser({
    required String name,
    required String userEmail,
    required String phoneNo,
    required String password,
    required String role,
    String? aadhaarNumber,
    double? lat,
    double? lng,
  }) async {
    try {
      Map<String, dynamic> requestBody = {
        "name": name,
        "userEmail": userEmail,
        "phoneNo": phoneNo,
        "pass": password,
        "role": role.toLowerCase(),
        "aadhaarNumber": aadhaarNumber ?? "",
        "lat": lat,
        "lng": lng,
      };

      final response = await http.post(
        Uri.parse("$baseUrl/registration"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(requestBody),
      );

      print("REGISTER STATUS CODE: ${response.statusCode}");
      print("REGISTER RESPONSE: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data["status"] == true || data["success"] == true) {
          return true;
        }
      }

      return false;
    } catch (e) {
      print("❌ Registration Error: $e");
      return false;
    }
  }

  // ==========================
  // LOGIN USER + SAVE DATA
  // ==========================
  static Future<Map<String, dynamic>> loginUser({
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "userEmail": email,
          "pass": password,
          "role": role.toLowerCase(),
        }),
      );

      print("LOGIN STATUS CODE: ${response.statusCode}");
      print("LOGIN RESPONSE: ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          (data["status"] == true || data["success"] == true)) {
        final prefs = await SharedPreferences.getInstance();

        await prefs.setString("userId", data["userId"]?.toString() ?? "");
        await prefs.setString("role", data["role"]?.toString() ?? "");
        await prefs.setString("name", data["name"]?.toString() ?? "");
        await prefs.setString("phoneNo", data["phoneNo"]?.toString() ?? "");
        await prefs.setString("userEmail", data["userEmail"]?.toString() ?? "");

       
if (data["customerId"] != null) {
  await prefs.setString("customerId", data["customerId"]);
}

if (data["mechanicId"] != null) {
  await prefs.setString("mechanicId", data["mechanicId"]);
}

        return {
          "success": true,
          "userId": data["userId"],
          "role": data["role"],
          "mechanicId": data["mechanicId"],
          "message": data["message"] ?? "Login Successful"
        };
      }

      return {
        "success": false,
        "message": data["message"] ?? "Login failed"
      };
    } catch (e) {
      print("❌ Login Error: $e");
      return {
        "success": false,
        "message": "Something went wrong"
      };
    }
  }

  // ==========================
  // GET NORMAL USER PROFILE
  // ==========================
  static Future<Map<String, dynamic>> getProfile(String userId) async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/profile/$userId"),
      );

      print("GET PROFILE STATUS: ${response.statusCode}");
      print("GET PROFILE RESPONSE: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["status"] == true || data["success"] == true) {
          return data["data"] ?? {};
        }
      }

      return {};
    } catch (e) {
      print("❌ Get Profile Error: $e");
      return {};
    }
  }

  // ==========================
  // UPDATE NORMAL USER PROFILE
  // ==========================
  static Future<bool> updateProfile({
    required String userId,
    required String name,
    required String phoneNo,
    required String userEmail,
  }) async {
    try {
      final response = await http.put(
        Uri.parse("$baseUrl/update/$userId"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "name": name,
          "phoneNo": phoneNo,
          "userEmail": userEmail,
        }),
      );

      print("UPDATE STATUS: ${response.statusCode}");
      print("UPDATE RESPONSE: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["status"] == true || data["success"] == true) {
          return true;
        }
      }

      return false;
    } catch (e) {
      print("❌ Update Profile Error: $e");
      return false;
    }
  }

  // ==========================
  // GET MECHANIC PROFILE
  // ==========================
  static Future<Map<String, dynamic>> getMechanicProfile(String mechanicId) async {
    try {
      final response = await http.get(
        Uri.parse("$mechanicBaseUrl/profile/$mechanicId"),
      );

      print("GET MECHANIC PROFILE STATUS: ${response.statusCode}");
      print("GET MECHANIC PROFILE RESPONSE: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["status"] == true || data["success"] == true) {
          return data["data"] ?? {};
        }
      }

      return {};
    } catch (e) {
      print("❌ Get Mechanic Profile Error: $e");
      return {};
    }
  }

  // ==========================
  // UPDATE MECHANIC PROFILE
  // ==========================
  static Future<bool> updateMechanicProfile({
    required String mechanicId,
    required String name,
    required String phoneNo,
    required String userEmail,
    required String aadhaarNumber,
  }) async {
    try {
      final response = await http.put(
        Uri.parse("$mechanicBaseUrl/profile/$mechanicId"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "name": name,
          "phoneNo": phoneNo,
          "userEmail": userEmail,
          "aadhaarNumber": aadhaarNumber,
        }),
      );

      print("UPDATE MECHANIC PROFILE STATUS: ${response.statusCode}");
      print("UPDATE MECHANIC PROFILE RESPONSE: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["status"] == true || data["success"] == true) {
          return true;
        }
      }

      return false;
    } catch (e) {
      print("❌ Update Mechanic Profile Error: $e");
      return false;
    }
  }

  // ==========================
  // GET NEAREST MECHANICS
  // ==========================
  static Future<List<dynamic>> getNearestMechanics({
    required double userLat,
    required double userLng,
  }) async {
    try {
      final response = await http.get(
        Uri.parse("$mechanicBaseUrl/nearest-mechanics?lat=$userLat&lng=$userLng"),
      );

      print("NEAREST STATUS CODE: ${response.statusCode}");
      print("NEAREST RESPONSE: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["status"] == true || data["success"] == true) {
          return data["data"] ?? [];
        }
      }

      return [];
    } catch (e) {
      print("❌ Nearest Error: $e");
      return [];
    }
  }

  // ==========================
  // GOOGLE LOGIN (Optional)
  // ==========================
  static Future<bool> loginWithGoogle() async {
    try {
      print("Google login clicked");
      return false;
    } catch (e) {
      print("❌ Google Login Error: $e");
      return false;
    }
  }
}