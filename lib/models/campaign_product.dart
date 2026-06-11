class CampaignProduct {
  final String id;
  final String businessId;

  /// Ürün adı
  /// Örn: Corona, Efes, Kahve, Tatlı
  final String name;

  /// Kategori
  /// Örn: Bira, İçecek, Kahve, Tatlı, Yemek
  final String category;

  /// Açıklama
  final String description;

  /// Ürün aktif mi?
  final bool isActive;

  final DateTime createdAt;

  const CampaignProduct({
    required this.id,
    required this.businessId,
    required this.name,
    required this.category,
    required this.description,
    required this.isActive,
    required this.createdAt,
  });

  CampaignProduct copyWith({
    String? id,
    String? businessId,
    String? name,
    String? category,
    String? description,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return CampaignProduct(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'businessId': businessId,
      'name': name,
      'category': category,
      'description': description,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory CampaignProduct.fromJson(Map<String, dynamic> json) {
    return CampaignProduct(
      id: json['id'] ?? '',
      businessId: json['businessId'] ?? '',
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      description: json['description'] ?? '',
      isActive: json['isActive'] ?? true,
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}