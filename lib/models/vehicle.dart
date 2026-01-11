class Vehicle {
  final String id;
  final String userId;
  final String customerId;
  final String vehicleNumber;
  final String make;
  final String model;
  final int? year;
  final String? color;
  final String? vinNumber;
  final int? mileage;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Vehicle({
    required this.id,
    required this.userId,
    required this.customerId,
    required this.vehicleNumber,
    required this.make,
    required this.model,
    this.year,
    this.color,
    this.vinNumber,
    this.mileage,
    required this.createdAt,
    this.updatedAt,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      customerId: json['customer_id'] as String,
      vehicleNumber: json['vehicle_number'] as String,
      make: json['make'] as String,
      model: json['model'] as String,
      year: json['year'] as int?,
      color: json['color'] as String?,
      vinNumber: json['vin_number'] as String?,
      mileage: json['mileage'] as int?,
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
      'customer_id': customerId,
      'vehicle_number': vehicleNumber,
      'make': make,
      'model': model,
      'year': year,
      'color': color,
      'vin_number': vinNumber,
      'mileage': mileage,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
  
  String get displayName => '$make $model${year != null ? " ($year)" : ""}';
}
