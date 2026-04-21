import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Ubah ke false jika API backend sudah siap
  static const bool useMockData = true; 

  static const String baseUrl = 'https://stokku.id/api';
  static String? _token;

  static Future<String?> getToken() async {
    if (_token != null) return _token;
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    return _token;
  }

  static Future<void> setToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  static Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_data');
  }

  static Map<String, String> _headers({bool withAuth = true}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (withAuth && _token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  // GET request
  static Future<ApiResponse> get(String endpoint, {Map<String, String>? params}) async {
    if (useMockData) return _getMockResponse(endpoint, 'GET');
    try {
      var uri = Uri.parse('$baseUrl/$endpoint');
      if (params != null) uri = uri.replace(queryParameters: params);
      final response = await http.get(uri, headers: _headers()).timeout(const Duration(seconds: 30));
      return _handleResponse(response);
    } catch (e) { return ApiResponse(success: false, message: 'Koneksi gagal: $e'); }
  }

  // POST request
  static Future<ApiResponse> post(String endpoint, {Map<String, dynamic>? body}) async {
    if (useMockData) return _getMockResponse(endpoint, 'POST', body: body);
    try {
      final uri = Uri.parse('$baseUrl/$endpoint');
      final response = await http.post(uri, headers: _headers(), body: body != null ? jsonEncode(body) : null).timeout(const Duration(seconds: 30));
      return _handleResponse(response);
    } catch (e) { return ApiResponse(success: false, message: 'Koneksi gagal: $e'); }
  }

  // PUT request
  static Future<ApiResponse> put(String endpoint, {Map<String, dynamic>? body}) async {
    if (useMockData) return _getMockResponse(endpoint, 'PUT', body: body);
    try {
      final uri = Uri.parse('$baseUrl/$endpoint');
      final response = await http.put(uri, headers: _headers(), body: body != null ? jsonEncode(body) : null).timeout(const Duration(seconds: 30));
      return _handleResponse(response);
    } catch (e) { return ApiResponse(success: false, message: 'Koneksi gagal: $e'); }
  }

  // DELETE request
  static Future<ApiResponse> delete(String endpoint) async {
    if (useMockData) return _getMockResponse(endpoint, 'DELETE');
    try {
      final uri = Uri.parse('$baseUrl/$endpoint');
      final response = await http.delete(uri, headers: _headers()).timeout(const Duration(seconds: 30));
      return _handleResponse(response);
    } catch (e) { return ApiResponse(success: false, message: 'Koneksi gagal: $e'); }
  }

  static ApiResponse _handleResponse(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiResponse(success: true, data: body is Map<String, dynamic> ? body['data'] ?? body : body, message: body is Map ? body['message'] ?? 'Success' : 'Success');
      } else if (response.statusCode == 401) {
        return ApiResponse(success: false, message: 'Sesi habis, silakan login kembali');
      } else {
        return ApiResponse(success: false, message: body['message'] ?? 'Terjadi kesalahan (${response.statusCode})');
      }
    } catch (e) { return ApiResponse(success: false, message: 'Gagal memproses respons server'); }
  }

  // ==========================================
  // DUMMY DATA UNTUK TESTING TANPA BACKEND
  // ==========================================
  static Future<ApiResponse> _getMockResponse(String endpoint, String method, {Map<String, dynamic>? body}) async {
    await Future.delayed(const Duration(milliseconds: 600)); // Simulasi loading

    if (method == 'POST' || method == 'PUT' || method == 'DELETE') {
      if (endpoint == 'login') {
        bool isAdmin = body?['email'] == 'admin@stokku.id';
        return ApiResponse(success: true, message: 'Login Mock Berhasil', data: <String, dynamic>{
          'token': 'mock_token_123',
          'user': <String, dynamic>{'id': 1, 'role_id': isAdmin ? 1 : 2, 'name': isAdmin ? 'Admin Dummy' : 'Kasir Dummy', 'email': body?['email'] ?? 'dummy@stokku.id', 'role_display_name': isAdmin ? 'Admin' : 'Kasir'}
        });
      }
      return ApiResponse(success: true, message: 'Aksi berhasil (Mode Dummy)', data: body);
    }

    dynamic mockData;
    if (endpoint == 'products') {
      mockData = [
        {'id': 1, 'name': 'Jelly Powder Melon', 'stock': 120, 'base_price': 10000, 'unit_price': 15000, 'grosir_price': 14000, 'reseller_price': 13000, 'category_id': 1, 'status': 'active', 'is_manufacture': false},
        {'id': 2, 'name': 'Sari Kelapa', 'stock': 5, 'base_price': 5000, 'unit_price': 8000, 'grosir_price': 7500, 'reseller_price': 7000, 'category_id': 2, 'status': 'active', 'is_manufacture': true},
        {'id': 3, 'name': 'Mutiara', 'stock': 8, 'base_price': 12000, 'unit_price': 16000, 'grosir_price': 15000, 'reseller_price': 14500, 'category_id': 1, 'status': 'active', 'is_manufacture': false},
      ];
    } else if (endpoint == 'customers') {
      mockData = [
        {'id': 1, 'name': 'Bapak Budi', 'type': 'customer', 'phone': '08123456789', 'address': 'Jl. Merdeka 1'},
        {'id': 2, 'name': 'Toko Sumber Rejeki', 'type': 'pasar', 'phone': '08987654321', 'address': 'Pasar Induk'},
        {'id': 3, 'name': 'Akun Shopee', 'type': 'shopee', 'phone': '-', 'address': 'Online'},
      ];
    } else if (endpoint == 'suppliers') {
      mockData = [
        {'id': 1, 'name': 'PT Sumber Bahan', 'phone': '021-98765', 'address': 'Jakarta Barat'},
        {'id': 2, 'name': 'Toko Plastik Maju', 'phone': '08512345', 'address': 'Jakarta Pusat'},
      ];
    } else if (endpoint == 'orders') {
      mockData = [
        {'id': 1, 'order_number': 'ORD-20260421-001', 'total_price': 150000, 'shipping_cost': 0, 'status': 'completed', 'payment_status': 'paid', 'order_date': '2026-04-21', 'customer_name': 'Bapak Budi', 'customer_id': 1, 'user_id': 1},
        {'id': 2, 'order_number': 'ORD-20260421-002', 'total_price': 350000, 'shipping_cost': 15000, 'status': 'processing', 'payment_status': 'unpaid', 'order_date': '2026-04-21', 'customer_name': 'Toko Sumber Rejeki', 'customer_id': 2, 'user_id': 2},
        {'id': 3, 'order_number': 'ORD-20260420-003', 'total_price': 75000, 'shipping_cost': 0, 'status': 'completed', 'payment_status': 'partial', 'order_date': '2026-04-20', 'customer_name': 'Akun Shopee', 'customer_id': 3, 'user_id': 2},
      ];
    } else if (endpoint == 'incoming-products') {
      mockData = [
        {'id': 1, 'order_number': 'INC-001', 'supplier_id': 1, 'total_price': 1500000, 'status': 'completed', 'payment_status': 'paid', 'incoming_date': '2026-04-18', 'supplier_name': 'PT Sumber Bahan', 'user_id': 1},
        {'id': 2, 'order_number': 'INC-002', 'supplier_id': 2, 'total_price': 450000, 'status': 'pending', 'payment_status': 'unpaid', 'incoming_date': '2026-04-20', 'supplier_name': 'Toko Plastik Maju', 'user_id': 1},
      ];
    } else if (endpoint == 'manufactures') {
      mockData = [
        {'id': 1, 'code': 'PRD-001', 'type': 'mass', 'manufacture_date': '2026-04-19', 'total_price': 500000, 'user_id': 1, 'user_name': 'Admin Dummy'},
      ];
    } else if (endpoint == 'expenses') {
      mockData = [
        {'id': 1, 'description': 'Beli lakban & isolasi', 'qty': 5, 'price': 15000, 'total_price': 75000, 'date': '2026-04-21', 'user_id': 1, 'user_name': 'Admin Dummy'},
        {'id': 2, 'description': 'Biaya listrik', 'qty': 1, 'price': 250000, 'total_price': 250000, 'date': '2026-04-20', 'user_id': 1, 'user_name': 'Admin Dummy'},
      ];
    } else if (endpoint == 'users') {
      mockData = [
        {'id': 1, 'role_id': 1, 'name': 'Admin Dummy', 'email': 'admin@stokku.id', 'role_display_name': 'Admin'},
        {'id': 2, 'role_id': 2, 'name': 'Kasir Dummy', 'email': 'kasir@stokku.id', 'role_display_name': 'Kasir'},
      ];
    } else if (endpoint == 'categories') {
      mockData = [
        {'id': 1, 'name': 'Jelly Powder', 'status': 'active'},
        {'id': 2, 'name': 'Sari Kelapa', 'status': 'active'},
      ];
    } else if (endpoint == 'units') {
      mockData = [
        {'id': 1, 'name': 'Pcs'},
        {'id': 2, 'name': 'Dus'},
        {'id': 3, 'name': 'Kg'},
      ];
    } else {
      mockData = []; // Default empty list
    }

    return ApiResponse(success: true, message: 'Data Dummy (Bypass Mode)', data: mockData);
  }
}

class ApiResponse {
  final bool success;
  final dynamic data;
  final String message;

  ApiResponse({required this.success, this.data, this.message = ''});
}
