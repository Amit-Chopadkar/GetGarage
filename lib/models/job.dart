enum JobStatus {
  booked,
  inProgress,
  completed,
  cancelled;

  String get displayName {
    switch (this) {
      case JobStatus.booked:
        return 'Booked';
      case JobStatus.inProgress:
        return 'In Progress';
      case JobStatus.completed:
        return 'Completed';
      case JobStatus.cancelled:
        return 'Cancelled';
    }
  }
}

class Job {
  final String id;
  final String userId;
  final String jobCode;
  final String vehicleNumber;
  final String vehicleModel;
  final String customerName;
  final String customerPhone;
  final String description;
  final JobStatus status;
  final double? estimatedAmount;
  final double? finalAmount;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? completedAt;

  Job({
    required this.id,
    required this.userId,
    required this.jobCode,
    required this.vehicleNumber,
    required this.vehicleModel,
    required this.customerName,
    required this.customerPhone,
    required this.description,
    required this.status,
    this.estimatedAmount,
    this.finalAmount,
    required this.createdAt,
    this.updatedAt,
    this.completedAt,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      jobCode: json['job_code'] as String,
      vehicleNumber: json['vehicle_number'] as String,
      vehicleModel: json['vehicle_model'] as String,
      customerName: json['customer_name'] as String,
      customerPhone: json['customer_phone'] as String,
      description: json['description'] as String,
      status: JobStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => JobStatus.booked,
      ),
      estimatedAmount: json['estimated_amount'] != null 
          ? (json['estimated_amount'] as num).toDouble() 
          : null,
      finalAmount: json['final_amount'] != null 
          ? (json['final_amount'] as num).toDouble() 
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at'] as String) 
          : null,
      completedAt: json['completed_at'] != null 
          ? DateTime.parse(json['completed_at'] as String) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'job_code': jobCode,
      'vehicle_number': vehicleNumber,
      'vehicle_model': vehicleModel,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'description': description,
      'status': status.name,
      'estimated_amount': estimatedAmount,
      'final_amount': finalAmount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
    };
  }

  Job copyWith({
    String? id,
    String? userId,
    String? jobCode,
    String? vehicleNumber,
    String? vehicleModel,
    String? customerName,
    String? customerPhone,
    String? description,
    JobStatus? status,
    double? estimatedAmount,
    double? finalAmount,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? completedAt,
  }) {
    return Job(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      jobCode: jobCode ?? this.jobCode,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      description: description ?? this.description,
      status: status ?? this.status,
      estimatedAmount: estimatedAmount ?? this.estimatedAmount,
      finalAmount: finalAmount ?? this.finalAmount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
