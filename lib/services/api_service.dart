import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/auth_response.dart';

class ApiService {
  // Toggle this for offline testing without a real server
  static const bool isOfflineTest = true; 

  static const String baseUrl = "https://ailocity.diintech.com/api";

  Future<void> keepApiAlive() async {
    if (isOfflineTest) return;
    try {
      await http.get(Uri.parse("https://ailocity.diintech.com/"));
    } catch (e) {
      debugPrint("Keep-alive ping failed: $e");
    }
  }

  // 1. Cloudinary Image Upload
  Future<String?> uploadToCloudinary(File imageFile) async {
    const String cloudName = "fh1er8ls";       
    const String uploadPreset = "Ailocity"; 

    final url = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');
    
    try {
      final request = http.MultipartRequest('POST', url)
        ..fields['upload_preset'] = uploadPreset
        ..files.add(await http.MultipartFile.fromPath('file', imageFile.path));

      final response = await request.send();
      
      if (response.statusCode == 200) {
        final responseData = await response.stream.bytesToString();
        final jsonMap = jsonDecode(responseData);
        return jsonMap['secure_url'];
      }
      return null;
    } catch (e) {
      debugPrint("Cloudinary Error: $e");
      return null;
    }
  }

  // 2. Submit Audit to Backend
  Future<bool> submitAudit({
    required String shopName,
    required String feedback,
    required double lat,
    required double lng,
    required String selfieUrl,
    required String campaignId,
  }) async {
    if (isOfflineTest) {
      await Future.delayed(const Duration(seconds: 1)); // Simulate network lag
      return true;
    }

    try {
      final token = await getToken();
      final response = await http.post(
        Uri.parse("$baseUrl/field-user/surveys"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "routeId": campaignId, // Mapping campaignId to routeId as per Userflow.md
          "houseNumber": shopName,
          "ownerName": "Field Agent",
          "supportStatus": "Verified",
          "notes": feedback,
          "lat": lat,
          "lng": lng,
          "selfieUrl": selfieUrl,
        }),
      );

      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      debugPrint("Submit Audit Error: $e");
      return false;
    }
  }

  // Existing Auth Methods...
  Future<AuthResponse> googleLogin({
    required String idToken,
    required String email,
    required String name,
    String? photoUrl,
  }) async {
    if (isOfflineTest) {
      return AuthResponse(success: true, token: "mock_token", message: "Offline Success");
    }
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/auth/google"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "idToken": idToken,
          "email": email,
          "name": name,
          "photoUrl": photoUrl,
        }),
      );
      final authRes = AuthResponse.fromJson(jsonDecode(response.body));
      if (authRes.success && authRes.token != null) {
        await _saveToken(authRes.token!);
      }
      return authRes;
    } catch (e) {
      return AuthResponse(success: false, error: e.toString());
    }
  }

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('TOKEN_FIELD_USER', token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('TOKEN_FIELD_USER');
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('TOKEN_FIELD_USER');
  }
}
