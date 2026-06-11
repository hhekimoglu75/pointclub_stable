class PointRule {
  final String id;
  final String businessId;

  final double minAmount;
  final double maxAmount;
  final double pointPercent;

  final bool isActive;
  final DateTime createdAt;

  const PointRule({
    required this.id,
    required this.businessId,
    required this.minAmount,
    required this.maxAmount,
    required this.pointPercent,
    required this.isActive,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'businessId': businessId,
      'minAmount': minAmount,
      'maxAmount': maxAmount,
      'pointPercent': pointPercent,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory PointRule.fromJson(Map<String, dynamic> json) {
    return PointRule(
      id: json['id'] ?? '',
      businessId: json['businessId'] ?? '',
      minAmount: (json['minAmount'] ?? 0).toDouble(),
      maxAmount: (json['maxAmount'] ?? 0).toDouble(),
      pointPercent: (json['pointPercent'] ?? 0).toDouble(),
      isActive: json['isActive'] ?? true,
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}