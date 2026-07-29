import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/my_profile.dart';

class MyProfileService {
  Future<MyProfile> fetchMyProfile({required String token}) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/customer/me'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      return MyProfile.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load your profile (status ${response.statusCode})');
    }
  }

  Future<void> updateMyRemarks({required String token, required String remarks}) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/customer/me/remarks'),
      headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
      body: jsonEncode({'remarks': remarks}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to save remarks');
    }
  }
}