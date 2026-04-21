import '../models/product.dart';
import '../models/category.dart';
import '../models/unit_model.dart';
import '../models/customer.dart';
import '../models/supplier.dart';
import '../models/order.dart';
import '../models/incoming_product.dart';
import '../models/manufacture.dart';
import '../models/expense.dart';
import '../models/ingredient.dart';
import '../models/user.dart';
import 'api_service.dart';

class DataService {
  // ==================== PRODUCTS ====================
  static Future<List<Product>> getProducts({String? search, int? categoryId}) async {
    final params = <String, String>{};
    if (search != null && search.isNotEmpty) params['search'] = search;
    if (categoryId != null) params['category_id'] = '$categoryId';
    final res = await ApiService.get('products', params: params);
    if (res.success && res.data != null) {
      final list = res.data is List ? res.data : (res.data['data'] ?? []);
      return (list as List).map((e) => Product.fromJson(e)).toList();
    }
    return [];
  }

  static Future<ApiResponse> createProduct(Map<String, dynamic> data) =>
      ApiService.post('products', body: data);

  static Future<ApiResponse> updateProduct(int id, Map<String, dynamic> data) =>
      ApiService.put('products/$id', body: data);

  static Future<ApiResponse> deleteProduct(int id) =>
      ApiService.delete('products/$id');

  // ==================== CATEGORIES ====================
  static Future<List<Category>> getCategories() async {
    final res = await ApiService.get('categories');
    if (res.success && res.data != null) {
      final list = res.data is List ? res.data : (res.data['data'] ?? []);
      return (list as List).map((e) => Category.fromJson(e)).toList();
    }
    return [];
  }

  static Future<ApiResponse> createCategory(Map<String, dynamic> data) =>
      ApiService.post('categories', body: data);

  static Future<ApiResponse> updateCategory(int id, Map<String, dynamic> data) =>
      ApiService.put('categories/$id', body: data);

  static Future<ApiResponse> deleteCategory(int id) =>
      ApiService.delete('categories/$id');

  // ==================== UNITS ====================
  static Future<List<UnitModel>> getUnits() async {
    final res = await ApiService.get('units');
    if (res.success && res.data != null) {
      final list = res.data is List ? res.data : (res.data['data'] ?? []);
      return (list as List).map((e) => UnitModel.fromJson(e)).toList();
    }
    return [];
  }

  // ==================== CUSTOMERS ====================
  static Future<List<Customer>> getCustomers({String? search, String? type}) async {
    final params = <String, String>{};
    if (search != null && search.isNotEmpty) params['search'] = search;
    if (type != null) params['type'] = type;
    final res = await ApiService.get('customers', params: params);
    if (res.success && res.data != null) {
      final list = res.data is List ? res.data : (res.data['data'] ?? []);
      return (list as List).map((e) => Customer.fromJson(e)).toList();
    }
    return [];
  }

  static Future<ApiResponse> createCustomer(Map<String, dynamic> data) =>
      ApiService.post('customers', body: data);

  static Future<ApiResponse> updateCustomer(int id, Map<String, dynamic> data) =>
      ApiService.put('customers/$id', body: data);

  static Future<ApiResponse> deleteCustomer(int id) =>
      ApiService.delete('customers/$id');

  // ==================== SUPPLIERS ====================
  static Future<List<Supplier>> getSuppliers({String? search}) async {
    final params = <String, String>{};
    if (search != null && search.isNotEmpty) params['search'] = search;
    final res = await ApiService.get('suppliers', params: params);
    if (res.success && res.data != null) {
      final list = res.data is List ? res.data : (res.data['data'] ?? []);
      return (list as List).map((e) => Supplier.fromJson(e)).toList();
    }
    return [];
  }

  static Future<ApiResponse> createSupplier(Map<String, dynamic> data) =>
      ApiService.post('suppliers', body: data);

  static Future<ApiResponse> updateSupplier(int id, Map<String, dynamic> data) =>
      ApiService.put('suppliers/$id', body: data);

  static Future<ApiResponse> deleteSupplier(int id) =>
      ApiService.delete('suppliers/$id');

  // ==================== ORDERS ====================
  static Future<List<Order>> getOrders({String? search, String? status, String? paymentStatus}) async {
    final params = <String, String>{};
    if (search != null && search.isNotEmpty) params['search'] = search;
    if (status != null) params['status'] = status;
    if (paymentStatus != null) params['payment_status'] = paymentStatus;
    final res = await ApiService.get('orders', params: params);
    if (res.success && res.data != null) {
      final list = res.data is List ? res.data : (res.data['data'] ?? []);
      return (list as List).map((e) => Order.fromJson(e)).toList();
    }
    return [];
  }

  static Future<Order?> getOrderDetail(int id) async {
    final res = await ApiService.get('orders/$id');
    if (res.success && res.data != null) {
      return Order.fromJson(res.data);
    }
    return null;
  }

  static Future<ApiResponse> createOrder(Map<String, dynamic> data) =>
      ApiService.post('orders', body: data);

  static Future<ApiResponse> addOrderPayment(int orderId, Map<String, dynamic> data) =>
      ApiService.post('orders/$orderId/payments', body: data);

  // ==================== INCOMING PRODUCTS ====================
  static Future<List<IncomingProduct>> getIncomingProducts({String? search}) async {
    final params = <String, String>{};
    if (search != null && search.isNotEmpty) params['search'] = search;
    final res = await ApiService.get('incoming-products', params: params);
    if (res.success && res.data != null) {
      final list = res.data is List ? res.data : (res.data['data'] ?? []);
      return (list as List).map((e) => IncomingProduct.fromJson(e)).toList();
    }
    return [];
  }

  static Future<ApiResponse> createIncomingProduct(Map<String, dynamic> data) =>
      ApiService.post('incoming-products', body: data);

  // ==================== MANUFACTURES ====================
  static Future<List<Manufacture>> getManufactures({String? search}) async {
    final params = <String, String>{};
    if (search != null && search.isNotEmpty) params['search'] = search;
    final res = await ApiService.get('manufactures', params: params);
    if (res.success && res.data != null) {
      final list = res.data is List ? res.data : (res.data['data'] ?? []);
      return (list as List).map((e) => Manufacture.fromJson(e)).toList();
    }
    return [];
  }

  static Future<ApiResponse> createManufacture(Map<String, dynamic> data) =>
      ApiService.post('manufactures', body: data);

  // ==================== INGREDIENTS ====================
  static Future<List<Ingredient>> getIngredients() async {
    final res = await ApiService.get('ingredients');
    if (res.success && res.data != null) {
      final list = res.data is List ? res.data : (res.data['data'] ?? []);
      return (list as List).map((e) => Ingredient.fromJson(e)).toList();
    }
    return [];
  }

  // ==================== EXPENSES ====================
  static Future<List<Expense>> getExpenses({String? month}) async {
    final params = <String, String>{};
    if (month != null) params['month'] = month;
    final res = await ApiService.get('expenses', params: params);
    if (res.success && res.data != null) {
      final list = res.data is List ? res.data : (res.data['data'] ?? []);
      return (list as List).map((e) => Expense.fromJson(e)).toList();
    }
    return [];
  }

  static Future<ApiResponse> createExpense(Map<String, dynamic> data) =>
      ApiService.post('expenses', body: data);

  static Future<ApiResponse> updateExpense(int id, Map<String, dynamic> data) =>
      ApiService.put('expenses/$id', body: data);

  static Future<ApiResponse> deleteExpense(int id) =>
      ApiService.delete('expenses/$id');

  // ==================== USERS (Employees) ====================
  static Future<List<User>> getUsers() async {
    final res = await ApiService.get('users');
    if (res.success && res.data != null) {
      final list = res.data is List ? res.data : (res.data['data'] ?? []);
      return (list as List).map((e) => User.fromJson(e)).toList();
    }
    return [];
  }

  static Future<ApiResponse> createUser(Map<String, dynamic> data) =>
      ApiService.post('users', body: data);

  static Future<ApiResponse> updateUser(int id, Map<String, dynamic> data) =>
      ApiService.put('users/$id', body: data);

  static Future<ApiResponse> deleteUser(int id) =>
      ApiService.delete('users/$id');

  // ==================== DASHBOARD ====================
  static Future<Map<String, dynamic>> getDashboardData() async {
    final res = await ApiService.get('dashboard');
    if (res.success && res.data != null && res.data is Map<String, dynamic>) {
      return res.data;
    }
    return {};
  }
}
