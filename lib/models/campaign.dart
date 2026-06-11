class Campaign {
  final String id;
  final String businessId;

  /// Kampanya başlığı
  /// Örn: 3 Gün Üst Üste Gelene 500 Puan
  final String title;

  /// Açıklama
  final String description;

  /// Kampanya türü:
  /// spending  = Harcama bazlı
  /// visit     = Ziyaret bazlı
  /// point     = Puan bazlı
  /// birthday  = Doğum günü
  /// manual    = Manuel kampanya
  final String campaignType;

  /// Ödül türü:
  /// point = Ekstra puan
  /// gift  = Ürün / hizmet hediyesi
  /// discount = İndirim
  final String rewardType;

  /// Ödül değeri:
  /// point ise: 500
  /// discount ise: 10
  /// gift ise: 1
  final double rewardValue;

  /// Ödül açıklaması:
  /// Örn: 1 Kahve Bedava, Tatlı Bizden, %10 İndirim
  final String rewardDescription;

  /// Harcama şartı
  /// Örn: 5000 TL üzeri harcamaya kampanya
  final double requiredAmount;

  /// Ziyaret şartı
  /// Örn: 3 gün üst üste gelene kampanya
  final int requiredVisitCount;

  /// Puan şartı
  /// Örn: 100 puana 100 puan bizden
  final int requiredPoints;

  /// Üst üste gün şartı var mı?
  final bool requireConsecutiveDays;

  /// Aktif mi?
  final bool isActive;

  /// Otomatik çalışsın mı?
  final bool autoApply;

  /// Kampanya başlangıç / bitiş
  final DateTime startDate;
  final DateTime endDate;

  /// Müşteriye gönderilecek mail başlığı
  final String emailSubject;

  /// Müşteriye gönderilecek mail metni
  final String emailBody;

  /// Oluşturulma tarihi
  final DateTime createdAt;

  const Campaign({
    required this.id,
    required this.businessId,
    required this.title,
    required this.description,
    required this.campaignType,
    required this.rewardType,
    required this.rewardValue,
    required this.rewardDescription,
    required this.requiredAmount,
    required this.requiredVisitCount,
    required this.requiredPoints,
    required this.requireConsecutiveDays,
    required this.isActive,
    required this.autoApply,
    required this.startDate,
    required this.endDate,
    required this.emailSubject,
    required this.emailBody,
    required this.createdAt,
  });

  Campaign copyWith({
    String? id,
    String? businessId,
    String? title,
    String? description,
    String? campaignType,
    String? rewardType,
    double? rewardValue,
    String? rewardDescription,
    double? requiredAmount,
    int? requiredVisitCount,
    int? requiredPoints,
    bool? requireConsecutiveDays,
    bool? isActive,
    bool? autoApply,
    DateTime? startDate,
    DateTime? endDate,
    String? emailSubject,
    String? emailBody,
    DateTime? createdAt,
  }) {
    return Campaign(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      title: title ?? this.title,
      description: description ?? this.description,
      campaignType: campaignType ?? this.campaignType,
      rewardType: rewardType ?? this.rewardType,
      rewardValue: rewardValue ?? this.rewardValue,
      rewardDescription: rewardDescription ?? this.rewardDescription,
      requiredAmount: requiredAmount ?? this.requiredAmount,
      requiredVisitCount: requiredVisitCount ?? this.requiredVisitCount,
      requiredPoints: requiredPoints ?? this.requiredPoints,
      requireConsecutiveDays:
          requireConsecutiveDays ?? this.requireConsecutiveDays,
      isActive: isActive ?? this.isActive,
      autoApply: autoApply ?? this.autoApply,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      emailSubject: emailSubject ?? this.emailSubject,
      emailBody: emailBody ?? this.emailBody,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'businessId': businessId,
      'title': title,
      'description': description,
      'campaignType': campaignType,
      'rewardType': rewardType,
      'rewardValue': rewardValue,
      'rewardDescription': rewardDescription,
      'requiredAmount': requiredAmount,
      'requiredVisitCount': requiredVisitCount,
      'requiredPoints': requiredPoints,
      'requireConsecutiveDays': requireConsecutiveDays,
      'isActive': isActive,
      'autoApply': autoApply,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'emailSubject': emailSubject,
      'emailBody': emailBody,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Campaign.fromJson(Map<String, dynamic> json) {
    return Campaign(
      id: json['id'] ?? '',
      businessId: json['businessId'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      campaignType: json['campaignType'] ?? 'manual',
      rewardType: json['rewardType'] ?? 'point',
      rewardValue: (json['rewardValue'] ?? 0).toDouble(),
      rewardDescription: json['rewardDescription'] ?? '',
      requiredAmount: (json['requiredAmount'] ?? 0).toDouble(),
      requiredVisitCount: json['requiredVisitCount'] ?? 0,
      requiredPoints: json['requiredPoints'] ?? 0,
      requireConsecutiveDays: json['requireConsecutiveDays'] ?? false,
      isActive: json['isActive'] ?? true,
      autoApply: json['autoApply'] ?? false,
      startDate: DateTime.tryParse(json['startDate'] ?? '') ?? DateTime.now(),
      endDate:
          DateTime.tryParse(json['endDate'] ?? '') ??
          DateTime.now().add(const Duration(days: 30)),
      emailSubject: json['emailSubject'] ?? '',
      emailBody: json['emailBody'] ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}
