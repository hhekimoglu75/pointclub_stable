class Payment {
  final String id;
  final String businessId;
  final String businessName;

  final double amount;
  final String currency; // TRY / EUR / USD

  final String paymentMethod; // cash / bank / wise / pos / crypto
  final DateTime paymentDate;

  final String note;
  final DateTime createdAt;

  const Payment({
    required this.id,
    required this.businessId,
    required this.businessName,
    required this.amount,
    required this.currency,
    required this.paymentMethod,
    required this.paymentDate,
    required this.note,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'businessId': businessId,
      'businessName': businessName,
      'amount': amount,
      'currency': currency,
      'paymentMethod': paymentMethod,
      'paymentDate': paymentDate.toIso8601String(),
      'note': note,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'] ?? '',
      businessId: json['businessId'] ?? '',
      businessName: json['businessName'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      currency: json['currency'] ?? 'TRY',
      paymentMethod: json['paymentMethod'] ?? 'cash',
      paymentDate: DateTime.tryParse(json['paymentDate'] ?? '') ?? DateTime.now(),
      note: json['note'] ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}