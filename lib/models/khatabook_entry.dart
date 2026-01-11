class KhatabookEntry {
  final String id;
  final String userId;
  final String? customerId;
  final String entryType;
  final double amount;
  final String? description;
  final String? paymentMethod;
  final String? referenceNumber;
  final DateTime entryDate;
  final DateTime createdAt;

  KhatabookEntry({
    required this.id,
    required this.userId,
    this.customerId,
    required this.entryType,
    required this.amount,
    this.description,
    this.paymentMethod,
    this.referenceNumber,
    required this.entryDate,
    required this.createdAt,
  });

  factory KhatabookEntry.fromJson(Map<String, dynamic> json) {
    return KhatabookEntry(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      customerId: json['customer_id'] as String?,
      entryType: json['entry_type'] as String,
      amount: (json['amount'] as num).toDouble(),
      description: json['description'] as String?,
      paymentMethod: json['payment_method'] as String?,
      referenceNumber: json['reference_number'] as String?,
      entryDate: DateTime.parse(json['entry_date'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'customer_id': customerId,
      'entry_type': entryType,
      'amount': amount,
      'description': description,
      'payment_method': paymentMethod,
      'reference_number': referenceNumber,
      'entry_date': entryDate.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}
