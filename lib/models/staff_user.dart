enum StaffRole { businessOwner, manager, cashier, staff }

class StaffUser {
  final String id;
  final String businessId;
  final String fullName;
  final String email;
  final String phone;
  final String password;
  final StaffRole role;
  final bool isActive;

  final bool canScanQr;
  final bool canAddSale;
  final bool canSeeMembers;
  final bool canSeeReports;
  final bool canCreateCampaign;
  final bool canEditPointRules;
  final bool canManageStaff;
  final bool canAddBalance;
  final bool canRemoveBalance;
  final bool canGiveManualBonus;
  final bool canResetCustomerPassword;

  final DateTime createdAt;

  const StaffUser({
    required this.id,
    required this.businessId,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.password,
    required this.role,
    required this.isActive,
    required this.canScanQr,
    required this.canAddSale,
    required this.canSeeMembers,
    required this.canSeeReports,
    required this.canCreateCampaign,
    required this.canEditPointRules,
    required this.canManageStaff,
    required this.canAddBalance,
    required this.canRemoveBalance,
    required this.canGiveManualBonus,
    required this.canResetCustomerPassword,
    required this.createdAt,
  });

  bool get isOwner => role == StaffRole.businessOwner;

  static StaffRole roleFromString(String value) {
    switch (value) {
      case 'businessOwner':
        return StaffRole.businessOwner;
      case 'manager':
        return StaffRole.manager;
      case 'cashier':
        return StaffRole.cashier;
      default:
        return StaffRole.staff;
    }
  }

  static String roleToString(StaffRole role) {
    switch (role) {
      case StaffRole.businessOwner:
        return 'businessOwner';
      case StaffRole.manager:
        return 'manager';
      case StaffRole.cashier:
        return 'cashier';
      case StaffRole.staff:
        return 'staff';
    }
  }

  String get roleText {
    switch (role) {
      case StaffRole.businessOwner:
        return 'Ana Admin';
      case StaffRole.manager:
        return 'Müdür';
      case StaffRole.cashier:
        return 'Kasiyer';
      case StaffRole.staff:
        return 'Personel';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'businessId': businessId,
      'fullName': fullName,
      'email': email.toLowerCase(),
      'phone': phone,
      'password': password,
      'role': roleToString(role),
      'isActive': isActive,
      'canScanQr': canScanQr,
      'canAddSale': canAddSale,
      'canSeeMembers': canSeeMembers,
      'canSeeReports': canSeeReports,
      'canCreateCampaign': canCreateCampaign,
      'canEditPointRules': canEditPointRules,
      'canManageStaff': canManageStaff,
      'canAddBalance': canAddBalance,
      'canRemoveBalance': canRemoveBalance,
      'canGiveManualBonus': canGiveManualBonus,
      'canResetCustomerPassword': canResetCustomerPassword,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory StaffUser.fromJson(Map<String, dynamic> json) {
    return StaffUser(
      id: json['id'] ?? '',
      businessId: json['businessId'] ?? '',
      fullName: json['fullName'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      password: json['password'] ?? '',
      role: roleFromString(json['role'] ?? 'staff'),
      isActive: json['isActive'] ?? true,
      canScanQr: json['canScanQr'] ?? false,
      canAddSale: json['canAddSale'] ?? false,
      canSeeMembers: json['canSeeMembers'] ?? false,
      canSeeReports: json['canSeeReports'] ?? false,
      canCreateCampaign: json['canCreateCampaign'] ?? false,
      canEditPointRules: json['canEditPointRules'] ?? false,
      canManageStaff: json['canManageStaff'] ?? false,
      canAddBalance: json['canAddBalance'] ?? false,
      canRemoveBalance: json['canRemoveBalance'] ?? false,
      canGiveManualBonus: json['canGiveManualBonus'] ?? false,
      canResetCustomerPassword: json['canResetCustomerPassword'] ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}
