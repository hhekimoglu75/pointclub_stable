class Customer {
  final String id;

  /// Firebase Auth User ID
  final String authId;

  /// Ad Soyad
  final String fullName;

  /// Telefon
  final String phone;

  /// E-posta
  final String email;

  /// Doğum Tarihi
  final DateTime birthDate;

  /// Toplam Puan
  final int totalPoints;

  /// Hesap aktif mi?
  final bool isActive;

  /// Kayıt Tarihi
  final DateTime createdAt;

  const Customer({
    required this.id,
    required this.authId,
    required this.fullName,
    required this.phone,
    required this.email,
    required this.birthDate,
    required this.totalPoints,
    required this.isActive,
    required this.createdAt,
  });

  Customer copyWith({
    String? id,
    String? authId,
    String? fullName,
    String? phone,
    String? email,
    DateTime? birthDate,
    int? totalPoints,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return Customer(
      id: id ?? this.id,
      authId: authId ?? this.authId,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      birthDate: birthDate ?? this.birthDate,
      totalPoints: totalPoints ?? this.totalPoints,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'authId': authId,
      'fullName': fullName,
      'phone': phone,
      'email': email.toLowerCase(),
      'birthDate': birthDate.toIso8601String(),
      'totalPoints': totalPoints,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] ?? '',
      authId: json['authId'] ?? '',
      fullName: json['fullName'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      birthDate: DateTime.tryParse(json['birthDate'] ?? '') ?? DateTime(1990),
      totalPoints: json['totalPoints'] ?? 0,
      isActive: json['isActive'] ?? true,
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}