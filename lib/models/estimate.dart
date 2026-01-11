class Estimate {
  final String id;
  final String userId;
  final String estimateNumber;
  final String customerName;
  final String customerPhone;
  final String vehicleNumber;
  final String vehicleModel;
  final List<Map<String, dynamic>> items;
  final double subtotal;
  final double tax;
  final double total;
  final String? notes;
  final String status;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Estimate({
    required this.id,
    required this.userId,
    required this.estimateNumber,
    required this.customerName,
    required this.customerPhone,
    required this.vehicleNumber,
    required this.vehicleModel,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.total,
    this.notes,
    required this.status,
    required this.createdAt,
    this.updatedAt,
  });

  factory Estimate.fromJson(Map<String, dynamic> json) {
    return Estimate(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      estimateNumber: json['estimate_number'] as String,
      customerName: json['customer_name'] as String,
      customerPhone: json['customer_phone'] as String,
      vehicleNumber: json['vehicle_number'] as String,
      vehicleModel: json['vehicle_model'] as String,
      items: List<Map<String, dynamic>>.from(json['items'] as List? ?? []),
      subtotal: (json['subtotal'] as num).toDouble(),
      tax: (json['tax'] as num?)?.toDouble() ?? 0.0,
      total: (json['total'] as num).toDouble(),
      notes: json['notes'] as String?,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'estimate_number': estimateNumber,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'vehicle_number': vehicleNumber,
      'vehicle_model': vehicleModel,
      'items': items,
      'subtotal': subtotal,
      'tax': tax,
      'total': total,
      'notes': notes,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
