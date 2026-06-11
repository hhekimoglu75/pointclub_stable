enum StaffRole {
  admin,
  user,
}

class StaffUser {
  final String id;

  final String businessId;

  final String fullName;

  final String email;

  final String phone;

  final StaffRole role;

  final bool isActive;

  const StaffUser({
    required this.id,
    required this.businessId,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    required this.isActive,
  });
}