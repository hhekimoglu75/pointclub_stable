class CustomerReward {
  final String id;

  final String businessId;
  final String businessName;

  final String customerId;
  final String customerName;

  /// Ödül kataloğundaki ürün
  final String rewardId;

  /// Corona
  /// Kahve
  /// Tatlı
  final String rewardName;

  /// product
  /// discount
  /// coupon
  final String rewardType;

  /// Müşteride kaç adet var
  final int quantity;

  /// Kullanıldı mı?
  final bool isUsed;

  /// Kampanyadan mı geldi?
  final String sourceCampaignId;
  final String sourceCampaignName;

  final DateTime createdAt;

  /// Kullanıldıysa
  final DateTime? usedAt;

  const CustomerReward({
    required this.id,
    required this.businessId,
    required this.businessName,
    required this.customerId,
    required this.customerName,
    required this.rewardId,
    required this.rewardName,
    required this.rewardType,
    required this.quantity,
    required this.isUsed,
    required this.sourceCampaignId,
    required this.sourceCampaignName,
    required this.createdAt,
    this.usedAt,
  });

  CustomerReward copyWith({
    String? id,
    String? businessId,
    String? businessName,
    String? customerId,
    String? customerName,
    String? rewardId,
    String? rewardName,
    String? rewardType,
    int? quantity,
    bool? isUsed,
    String? sourceCampaignId,
    String? sourceCampaignName,
    DateTime? createdAt,
    DateTime? usedAt,
  }) {
    return CustomerReward(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      businessName: businessName ?? this.businessName,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      rewardId: rewardId ?? this.rewardId,
      rewardName: rewardName ?? this.rewardName,
      rewardType: rewardType ?? this.rewardType,
      quantity: quantity ?? this.quantity,
      isUsed: isUsed ?? this.isUsed,
      sourceCampaignId:
          sourceCampaignId ?? this.sourceCampaignId,
      sourceCampaignName:
          sourceCampaignName ?? this.sourceCampaignName,
      createdAt: createdAt ?? this.createdAt,
      usedAt: usedAt ?? this.usedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'businessId': businessId,
      'businessName': businessName,
      'customerId': customerId,
      'customerName': customerName,
      'rewardId': rewardId,
      'rewardName': rewardName,
      'rewardType': rewardType,
      'quantity': quantity,
      'isUsed': isUsed,
      'sourceCampaignId': sourceCampaignId,
      'sourceCampaignName': sourceCampaignName,
      'createdAt': createdAt.toIso8601String(),
      'usedAt': usedAt?.toIso8601String(),
    };
  }

  factory CustomerReward.fromJson(
    Map<String, dynamic> json,
  ) {
    return CustomerReward(
      id: json['id'] ?? '',
      businessId: json['businessId'] ?? '',
      businessName: json['businessName'] ?? '',
      customerId: json['customerId'] ?? '',
      customerName: json['customerName'] ?? '',
      rewardId: json['rewardId'] ?? '',
      rewardName: json['rewardName'] ?? '',
      rewardType: json['rewardType'] ?? 'product',
      quantity: json['quantity'] ?? 1,
      isUsed: json['isUsed'] ?? false,
      sourceCampaignId:
          json['sourceCampaignId'] ?? '',
      sourceCampaignName:
          json['sourceCampaignName'] ?? '',
      createdAt:
          DateTime.tryParse(
                json['createdAt'] ?? '',
              ) ??
              DateTime.now(),
      usedAt: json['usedAt'] == null
          ? null
          : DateTime.tryParse(
              json['usedAt'],
            ),
    );
  }
}