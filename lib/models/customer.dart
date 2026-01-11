class Customer {
  final String id;
  final String userId;
  final String name;
  final String phone;
  final String? email;
  final String? address;
  final int totalJobs;
  final double totalSpent;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Customer({
    required this.id,
    required this.userId,
    required this.name,
    required this.phone,
    this.email,
    this.address,
    this.totalJobs = 0,
    this.totalSpent = 0.0,
    required this.createdAt,
    this.updatedAt,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String?,
      address: json['address'] as String?,
      totalJobs: json['total_jobs'] as int? ?? 0,
      totalSpent: json['total_spent'] != null 
          ? (json['total_spent'] as num).toDouble() 
          : 0.0,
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
      'phone': phone,
      'email': email,
      'address': address,
      'total_jobs': totalJobs,
      'total_spent': totalSpent,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
