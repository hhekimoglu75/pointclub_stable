class Business {
  final String id;
  final String name;
  final String businessType;
  final String code;
  final String logoUrl;
  final String address;
  final String phone;
  final String email;

  final String ownerName;
  final String adminEmail;
  final String adminUsername;
  final String adminPassword;

  /// İşletmenin kendi panelinde kullanacağı puan oranı.
  /// Ana admin bunu yönetmeyecek.
  final double pointRate;
  final int welcomeBonus;
  final int birthdayBonus;

  /// Admin / Satış sözleşmesi bilgileri
  final double contractAmount;
  final String contractCurrency; // TRY / EUR / USD
  final DateTime contractStartDate;
  final DateTime contractEndDate;
  final String contractStatus; // active / expiring / expired / cancelled
  final String contractNote;

  final bool isActive;

  const Business({
    required this.id,
    required this.name,
    required this.businessType,
    required this.code,
    required this.logoUrl,
    required this.address,
    required this.phone,
    required this.email,
    required this.ownerName,
    required this.adminEmail,
    required this.adminUsername,
    required this.adminPassword,
    required this.pointRate,
    required this.welcomeBonus,
    required this.birthdayBonus,
    required this.contractAmount,
    required this.contractCurrency,
    required this.contractStartDate,
    required this.contractEndDate,
    required this.contractStatus,
    required this.contractNote,
    required this.isActive,
  });

  Business copyWith({
    String? id,
    String? name,
    String? businessType,
    String? code,
    String? logoUrl,
    String? address,
    String? phone,
    String? email,
    String? ownerName,
    String? adminEmail,
    String? adminUsername,
    String? adminPassword,
    double? pointRate,
    int? welcomeBonus,
    int? birthdayBonus,
    double? contractAmount,
    String? contractCurrency,
    DateTime? contractStartDate,
    DateTime? contractEndDate,
    String? contractStatus,
    String? contractNote,
    bool? isActive,
  }) {
    return Business(
      id: id ?? this.id,
      name: name ?? this.name,
      businessType: businessType ?? this.businessType,
      code: code ?? this.code,
      logoUrl: logoUrl ?? this.logoUrl,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      ownerName: ownerName ?? this.ownerName,
      adminEmail: adminEmail ?? this.adminEmail,
      adminUsername: adminUsername ?? this.adminUsername,
      adminPassword: adminPassword ?? this.adminPassword,
      pointRate: pointRate ?? this.pointRate,
      welcomeBonus: welcomeBonus ?? this.welcomeBonus,
      birthdayBonus: birthdayBonus ?? this.birthdayBonus,
      contractAmount: contractAmount ?? this.contractAmount,
      contractCurrency: contractCurrency ?? this.contractCurrency,
      contractStartDate: contractStartDate ?? this.contractStartDate,
      contractEndDate: contractEndDate ?? this.contractEndDate,
      contractStatus: contractStatus ?? this.contractStatus,
      contractNote: contractNote ?? this.contractNote,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'businessType': businessType,
      'code': code,
      'logoUrl': logoUrl,
      'address': address,
      'phone': phone,
      'email': email,
      'ownerName': ownerName,
      'adminEmail': adminEmail,
      'adminUsername': adminUsername,
      'adminPassword': adminPassword,
      'pointRate': pointRate,
      'welcomeBonus': welcomeBonus,
      'birthdayBonus': birthdayBonus,
      'contractAmount': contractAmount,
      'contractCurrency': contractCurrency,
      'contractStartDate': contractStartDate.toIso8601String(),
      'contractEndDate': contractEndDate.toIso8601String(),
      'contractStatus': contractStatus,
      'contractNote': contractNote,
      'isActive': isActive,
    };
  }

  factory Business.fromJson(Map<String, dynamic> json) {
    return Business(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      businessType: json['businessType'] ?? 'restaurant',
      code: json['code'] ?? '',
      logoUrl: json['logoUrl'] ?? '',
      address: json['address'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      ownerName: json['ownerName'] ?? '',
      adminEmail: json['adminEmail'] ?? '',
      adminUsername: json['adminUsername'] ?? json['adminEmail'] ?? '',
      adminPassword: json['adminPassword'] ?? '',
      pointRate: (json['pointRate'] ?? 1).toDouble(),
      welcomeBonus: json['welcomeBonus'] ?? 100,
      birthdayBonus: json['birthdayBonus'] ?? 250,
      contractAmount: (json['contractAmount'] ?? 0).toDouble(),
      contractCurrency: json['contractCurrency'] ?? 'TRY',
      contractStartDate:
          DateTime.tryParse(json['contractStartDate'] ?? '') ?? DateTime.now(),
      contractEndDate:
          DateTime.tryParse(json['contractEndDate'] ?? '') ??
          DateTime.now().add(const Duration(days: 365)),
      contractStatus: json['contractStatus'] ?? 'active',
      contractNote: json['contractNote'] ?? '',
      isActive: json['isActive'] ?? true,
    );
  }
}
