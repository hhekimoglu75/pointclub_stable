class PointTransaction {
  final String id;
  final String businessId;
  final String businessName;

  final String customerId;
  final String customerName;
  final String customerPhone;

  final double amountPaid;
  final double pointPercent;
  final int earnedPoints;

  final String type; // earn / spend / bonus
  final String note;

  final DateTime createdAt;

  const PointTransaction({
    required this.id,
    required this.businessId,
    required this.businessName,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.amountPaid,
    required this.pointPercent,
    required this.earnedPoints,
    required this.type,
    required this.note,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'businessId': businessId,
      'businessName': businessName,
      'customerId': customerId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'amountPaid': amountPaid,
      'pointPercent': pointPercent,
      'earnedPoints': earnedPoints,
      'type': type,
      'note': note,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory PointTransaction.fromJson(Map<String, dynamic> json) {
    return PointTransaction(
      id: json['id'] ?? '',
      businessId: json['businessId'] ?? '',
      businessName: json['businessName'] ?? '',
      customerId: json['customerId'] ?? '',
      customerName: json['customerName'] ?? '',
      customerPhone: json['customerPhone'] ?? '',
      amountPaid: (json['amountPaid'] ?? 0).toDouble(),
      pointPercent: (json['pointPercent'] ?? 0).toDouble(),
      earnedPoints: json['earnedPoints'] ?? 0,
      type: json['type'] ?? 'earn',
      note: json['note'] ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}