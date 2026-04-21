class Ingredient {
  final int id;
  final String name;
  final String type;
  final int categoryId;
  final int unitId;
  final double? price;
  final double? stock;
  final String? categoryName;
  final String? unitName;

  Ingredient({
    required this.id,
    required this.name,
    required this.type,
    required this.categoryId,
    required this.unitId,
    this.price,
    this.stock,
    this.categoryName,
    this.unitName,
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      type: json['type'] ?? 'barang',
      categoryId: json['category_id'] ?? 0,
      unitId: json['unit_id'] ?? 0,
      price: double.tryParse('${json['price']}'),
      stock: double.tryParse('${json['stock']}'),
      categoryName: json['category']?['name'],
      unitName: json['unit']?['name'],
    );
  }
}
