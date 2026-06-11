class RewardItem {
  final String id;

  final String businessId;

  /// Örn:
  /// Kahve
  /// Tatlı
  /// Pizza
  /// Hamburger
  final String name;

  /// Açıklama
  final String description;

  /// product
  /// discount
  /// coupon
  final String rewardType;

  /// Ürün fiyatı veya indirim değeri
  final double value;

  /// Aktif mi?
  final bool isActive;

  /// Stok takibi
  final bool trackStock;

  final int stockQuantity;

  /// Müşteri kaç puanla alabilir?
  final int requiredPoints;

  final DateTime createdAt;

  const RewardItem({
    required this.id,
    required this.businessId,
    required this.name,
    required this.description,
    required this.rewardType,
    required this.value,
    required this.isActive,
    required this.trackStock,
    required this.stockQuantity,
    required this.requiredPoints,
    required this.createdAt,
  });

  RewardItem copyWith({
    String? id,
    String? businessId,
    String? name,
    String? description,
    String? rewardType,
    double? value,
    bool? isActive,
    bool? trackStock,
    int? stockQuantity,
    int? requiredPoints,
    DateTime? createdAt,
  }) {
    return RewardItem(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      name: name ?? this.name,
      description: description ?? this.description,
      rewardType: rewardType ?? this.rewardType,
      value: value ?? this.value,
      isActive: isActive ?? this.isActive,
      trackStock: trackStock ?? this.trackStock,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      requiredPoints: requiredPoints ?? this.requiredPoints,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'businessId': businessId,
      'name': name,
      'description': description,
      'rewardType': rewardType,
      'value': value,
      'isActive': isActive,
      'trackStock': trackStock,
      'stockQuantity': stockQuantity,
      'requiredPoints': requiredPoints,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory RewardItem.fromJson(Map<String, dynamic> json) {
    return RewardItem(
      id: json['id'] ?? '',
      businessId: json['businessId'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      rewardType: json['rewardType'] ?? 'product',
      value: (json['value'] ?? 0).toDouble(),
      isActive: json['isActive'] ?? true,
      trackStock: json['trackStock'] ?? false,
      stockQuantity: json['stockQuantity'] ?? 0,
      requiredPoints: json['requiredPoints'] ?? 0,
      createdAt: DateTime.tryParse(
            json['createdAt'] ?? '',
          ) ??
          DateTime.now(),
    );
  }
}