import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/customer.dart';
import '../models/customer_detail.dart';

class CustomersService {
  Future<List<Customer>> fetchCustomers({required String token, String? search}) async {
    final queryParams = <String, String>{};
    if (search != null && search.isNotEmpty) {
      queryParams['search'] = search;
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/admin/customers')
        .replace(queryParameters: queryParams.isEmpty ? null : queryParams);

    final response = await http.get(uri, headers: {'Authorization': 'Bearer $token'});

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final List<dynamic> data = body['data'];
      return data.map((json) => Customer.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load customers (status ${response.statusCode})');
    }
  }

  Future<Map<String, dynamic>> createCustomer({
    required String token,
    required Map<String, dynamic> payload,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/admin/customers'),
      headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Failed to create customer');
    }
  }

  Future<CustomerDetail> fetchCustomerDetail({required String token, required String id}) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/admin/customers/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      return CustomerDetail.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load customer (status ${response.statusCode})');
    }
  }

  Future<void> updateProfile({
    required String token,
    required String id,
    required Map<String, dynamic> payload,
  }) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/admin/customers/$id'),
      headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update customer');
    }
  }

  Future<void> updateStatus({
    required String token,
    required String id,
    required int statusId,
    String? note,
  }) async {
    final response = await http.patch(
      Uri.parse('${ApiConfig.baseUrl}/admin/customers/$id/status'),
      headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
      body: jsonEncode({'statusId': statusId, if (note != null && note.isNotEmpty) 'note': note}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update status');
    }
  }

  Future<void> updateAdminRemarks({required String token, required String id, required String remarks}) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/admin/customers/$id/remarks'),
      headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
      body: jsonEncode({'remarks': remarks}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update remarks');
    }
  }

  Future<void> addDocument({required String token, required String id, required String documentName}) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/admin/customers/$id/documents'),
      headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
      body: jsonEncode({'documentName': documentName}),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to add document');
    }
  }

  Future<void> markDocumentReceived({required String token, required String id, required String docId}) async {
    final response = await http.patch(
      Uri.parse('${ApiConfig.baseUrl}/admin/customers/$id/documents/$docId'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update document');
    }
  }

  Future<void> markDocumentUnreceived({required String token, required String id, required String docId}) async {
    final response = await http.patch(
      Uri.parse('${ApiConfig.baseUrl}/admin/customers/$id/documents/$docId/unreceive'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update document');
    }
  }

  Future<void> deleteDocument({required String token, required String id, required String docId}) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/admin/customers/$id/documents/$docId'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to delete document');
    }
  }

  Future<Map<String, dynamic>> fetchCredentials({required String token, required String id}) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/admin/customers/$id/credentials'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load credentials (status ${response.statusCode})');
    }
  }

  Future<List<Map<String, dynamic>>> fetchAllCredentials({required String token}) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/admin/customers/credentials'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to load credentials (status ${response.statusCode})');
    }
  }

  Future<Map<String, dynamic>> resetPassword({
    required String token,
    required String id,
    required String newPassword,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/admin/customers/$id/reset-password'),
      headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
      body: jsonEncode({'newPassword': newPassword}),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to reset password');
    }
  }

  Future<void> deleteCustomer({required String token, required String id}) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/admin/customers/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to delete customer');
    }
  }
}