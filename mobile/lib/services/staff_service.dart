import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/staff_profile.dart';

class StaffService {
  Future<List<StaffProfile>> fetchStaff({required String token}) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/admin/staff'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => StaffProfile.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load staff (status ${response.statusCode})');
    }
  }
}