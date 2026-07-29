import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/application_status.dart';

class StatusesService {
  Future<List<ApplicationStatus>> fetchStatuses({required String token}) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/admin/statuses'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => ApplicationStatus.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load statuses (status ${response.statusCode})');
    }
  }
}