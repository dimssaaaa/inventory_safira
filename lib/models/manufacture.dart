import 'dart:convert';

class Manufacture {
  final int id;
  final String code;
  final String type;
  final String? manufactureDate;
  final String? productsJson;
  final int? totalPrice;
  final int userId;
  final String? createdAt;
  final String? userName;

  Manufacture({
    required this.id,
    required this.code,
    this.type = 'manufacture',
    this.manufactureDate,
    this.productsJson,
    this.totalPrice,
    required this.userId,
    this.createdAt,
    this.userName,
  });

  factory Manufacture.fromJson(Map<String, dynamic> json) {
    String? prodJson;
    if (json['products'] is String) {
      prodJson = json['products'];
    } else if (json['products'] is List) {
      prodJson = jsonEncode(json['products']);
    }
    return Manufacture(
      id: json['id'] ?? 0,
      code: json['code'] ?? '',
      type: json['type'] ?? 'manufacture',
      manufactureDate: json['manufacture_date'],
      productsJson: prodJson,
      totalPrice: json['total_price'],
      userId: json['user_id'] ?? 0,
      createdAt: json['created_at'],
      userName: json['user']?['name'],
    );
  }

  List<Map<String, dynamic>> get productsList {
    if (productsJson == null) return [];
    try {
      return List<Map<String, dynamic>>.from(jsonDecode(productsJson!));
    } catch (_) {
      return [];
    }
  }
}
