class CustomerProductCounter {
  final String id;

  final String businessId;
  final String customerId;
  final String customerName;

  final String productId;
  final String productName;

  /// Müşteri bu üründen kaç adet aldı/içti
  final int currentCount;

  /// Kampanya için hedef adet
  /// Örn: 5 Corona
  final int targetCount;

  /// Hedef tamamlandı mı?
  final bool isCompleted;

  /// Sayaç sıfırlandı mı?
  final bool isRedeemed;

  final DateTime lastUpdatedAt;
  final DateTime createdAt;

  const CustomerProductCounter({
    required this.id,
    required this.businessId,
    required this.customerId,
    required this.customerName,
    required this.productId,
    required this.productName,
    required this.currentCount,
    required this.targetCount,
    required this.isCompleted,
    required this.isRedeemed,
    required this.lastUpdatedAt,
    required this.createdAt,
  });

  CustomerProductCounter copyWith({
    String? id,
    String? businessId,
    String? customerId,
    String? customerName,
    String? productId,
    String? productName,
    int? currentCount,
    int? targetCount,
    bool? isCompleted,
    bool? isRedeemed,
    DateTime? lastUpdatedAt,
    DateTime? createdAt,
  }) {
    return CustomerProductCounter(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      currentCount: currentCount ?? this.currentCount,
      targetCount: targetCount ?? this.targetCount,
      isCompleted: isCompleted ?? this.isCompleted,
      isRedeemed: isRedeemed ?? this.isRedeemed,
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'businessId': businessId,
      'customerId': customerId,
      'customerName': customerName,
      'productId': productId,
      'productName': productName,
      'currentCount': currentCount,
      'targetCount': targetCount,
      'isCompleted': isCompleted,
      'isRedeemed': isRedeemed,
      'lastUpdatedAt': lastUpdatedAt.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory CustomerProductCounter.fromJson(Map<String, dynamic> json) {
    return CustomerProductCounter(
      id: json['id'] ?? '',
      businessId: json['businessId'] ?? '',
      customerId: json['customerId'] ?? '',
      customerName: json['customerName'] ?? '',
      productId: json['productId'] ?? '',
      productName: json['productName'] ?? '',
      currentCount: json['currentCount'] ?? 0,
      targetCount: json['targetCount'] ?? 0,
      isCompleted: json['isCompleted'] ?? false,
      isRedeemed: json['isRedeemed'] ?? false,
      lastUpdatedAt:
          DateTime.tryParse(json['lastUpdatedAt'] ?? '') ?? DateTime.now(),
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}