class InventoryItem {
  final String id;
  final String userId;
  final String name;
  final String? description;
  final String? category;
  final String? partNumber;
  final int quantity;
  final int? minQuantity;
  final double? unitPrice;
  final String? supplier;
  final DateTime createdAt;
  final DateTime? updatedAt;

  InventoryItem({
    required this.id,
    required this.userId,
    required this.name,
    this.description,
    this.category,
    this.partNumber,
    required this.quantity,
    this.minQuantity,
    this.unitPrice,
    this.supplier,
    required this.createdAt,
    this.updatedAt,
  });

  bool get isLowStock => minQuantity != null && quantity <= minQuantity!;
  
  double get totalValue => (unitPrice ?? 0) * quantity;

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      category: json['category'] as String?,
      partNumber: json['part_number'] as String?,
      quantity: json['quantity'] as int,
      minQuantity: json['min_quantity'] as int?,
      unitPrice: json['unit_price'] != null 
          ? (json['unit_price'] as num).toDouble() 
          : null,
      supplier: json['supplier'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at'] as String) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'description': description,
      'category': category,
      'part_number': partNumber,
      'quantity': quantity,
      'min_quantity': minQuantity,
      'unit_price': unitPrice,
      'supplier': supplier,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
