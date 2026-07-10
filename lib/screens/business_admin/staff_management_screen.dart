import 'package:flutter/material.dart';

import '../../models/business.dart';
import '../../models/staff_user.dart';
import '../../services/staff_user_service.dart';
import '../../services/password_hash_service.dart';

class StaffManagementScreen extends StatelessWidget {
  final Business business;

  const StaffManagementScreen({super.key, required this.business});

  void openAddStaffSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => AddStaffSheet(business: business),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('Personel Yönetimi'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        onPressed: () => openAddStaffSheet(context),
        icon: const Icon(Icons.person_add),
        label: const Text('Personel Ekle'),
      ),
      body: StreamBuilder<List<StaffUser>>(
        stream: StaffUserService.watchByBusiness(business.id),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Personeller yüklenemedi'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final users = snapshot.data!;

          if (users.isEmpty) {
            return const Center(
              child: Text(
                'Henüz personel yok',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(18),
                  leading: CircleAvatar(
                    backgroundColor: user.isActive ? Colors.green : Colors.grey,
                    child: const Icon(
                      Icons.manage_accounts,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(
                    user.fullName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${user.email}\n'
                    '${user.phone}\n'
                    'Rol: ${user.roleText}\n'
                    'Durum: ${user.isActive ? "Aktif" : "Pasif"}',
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) =>
                          AddStaffSheet(business: business, existingUser: user),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class AddStaffSheet extends StatefulWidget {
  final Business business;

  final StaffUser? existingUser;

  const AddStaffSheet({super.key, required this.business, this.existingUser});

  @override
  State<AddStaffSheet> createState() => _AddStaffSheetState();
}

class _AddStaffSheetState extends State<AddStaffSheet> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();

  StaffRole role = StaffRole.cashier;
  bool isActive = true;

  bool canScanQr = true;
  bool canAddSale = true;
  bool canSeeMembers = false;
  bool canSeeReports = false;
  bool canCreateCampaign = false;
  bool canEditPointRules = false;
  bool canManageStaff = false;
  bool canAddBalance = false;
  bool canRemoveBalance = false;
  bool canGiveManualBonus = false;
  bool canResetCustomerPassword = false;

  bool isSaving = false;

  bool get isEdit => widget.existingUser != null;

  void applyRoleDefaults(StaffRole selectedRole) {
    setState(() {
      role = selectedRole;

      if (role == StaffRole.businessOwner) {
        canScanQr = true;
        canAddSale = true;
        canSeeMembers = true;
        canSeeReports = true;
        canCreateCampaign = true;
        canEditPointRules = true;
        canManageStaff = true;
        canAddBalance = true;
        canRemoveBalance = true;
        canGiveManualBonus = true;
        canResetCustomerPassword = true;
        canResetCustomerPassword = true;
      } else if (role == StaffRole.manager) {
        canScanQr = true;
        canAddSale = true;
        canSeeMembers = true;
        canSeeReports = true;
        canCreateCampaign = true;
        canEditPointRules = false;
        canManageStaff = false;
        canAddBalance = false;
        canRemoveBalance = false;
        canGiveManualBonus = true;
      } else if (role == StaffRole.cashier) {
        canScanQr = true;
        canAddSale = true;
        canSeeMembers = false;
        canSeeReports = false;
        canCreateCampaign = false;
        canEditPointRules = false;
        canManageStaff = false;
        canAddBalance = false;
        canRemoveBalance = false;
        canGiveManualBonus = false;
        canResetCustomerPassword = false;
      } else {
        canScanQr = false;
        canAddSale = false;
        canSeeMembers = false;
        canSeeReports = false;
        canCreateCampaign = false;
        canEditPointRules = false;
        canManageStaff = false;
        canAddBalance = false;
        canRemoveBalance = false;
        canGiveManualBonus = false;
        canResetCustomerPassword = false;
      }
    });
  }

  @override
  void initState() {
    super.initState();

    final user = widget.existingUser;
    if (user == null) return;

    nameController.text = user.fullName;
    emailController.text = user.email;
    phoneController.text = user.phone;
    passwordController.text = user.password;

    role = user.role;
    isActive = user.isActive;

    canScanQr = user.canScanQr;
    canAddSale = user.canAddSale;
    canSeeMembers = user.canSeeMembers;
    canSeeReports = user.canSeeReports;
    canCreateCampaign = user.canCreateCampaign;
    canEditPointRules = user.canEditPointRules;
    canManageStaff = user.canManageStaff;
    canAddBalance = user.canAddBalance;
    canRemoveBalance = user.canRemoveBalance;
    canGiveManualBonus = user.canGiveManualBonus;
    canResetCustomerPassword = user.canResetCustomerPassword;
  }

  Future<void> saveStaff() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim().toLowerCase();
    final phone = phoneController.text.trim();
    final password = passwordController.text.trim();

    if (name.isEmpty || email.isEmpty || (!isEdit && password.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ad, e-posta ve şifre zorunlu')),
      );
      return;
    }

    final storedPassword = isEdit && password.isEmpty
        ? widget.existingUser!.password
        : PasswordHashService.hash(password);

    setState(() => isSaving = true);

    final staff = StaffUser(
      id:
          widget.existingUser?.id ??
          'STAFF-${DateTime.now().millisecondsSinceEpoch}',
      businessId: widget.business.id,
      fullName: name,
      email: email,
      phone: phone,
      password: storedPassword,
      role: role,
      isActive: isActive,
      canScanQr: canScanQr,
      canAddSale: canAddSale,
      canSeeMembers: canSeeMembers,
      canSeeReports: canSeeReports,
      canCreateCampaign: canCreateCampaign,
      canEditPointRules: canEditPointRules,
      canManageStaff: canManageStaff,
      canAddBalance: canAddBalance,
      canRemoveBalance: canRemoveBalance,
      canGiveManualBonus: canGiveManualBonus,
      canResetCustomerPassword: canResetCustomerPassword,
      createdAt: widget.existingUser?.createdAt ?? DateTime.now(),
    );

    if (isEdit) {
      await StaffUserService.updateStaffUser(staff);
    } else {
      await StaffUserService.addStaffUser(staff);
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Widget permissionTile(
    String title,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      title: Text(title),
      dense: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 22,
        right: 22,
        top: 22,
        bottom: MediaQuery.of(context).viewInsets.bottom + 22,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isEdit ? 'Personel Düzenle' : 'Personel Ekle',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Ad Soyad'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'E-posta'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneController,
              decoration: const InputDecoration(labelText: 'Telefon'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: passwordController,
              decoration: const InputDecoration(labelText: 'Şifre'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<StaffRole>(
              initialValue: role,
              decoration: const InputDecoration(labelText: 'Rol'),
              items: StaffRole.values.map((r) {
                return DropdownMenuItem(
                  value: r,
                  child: Text(
                    StaffUser(
                      id: '',
                      businessId: '',
                      fullName: '',
                      email: '',
                      phone: '',
                      password: '',
                      role: r,
                      isActive: true,
                      canScanQr: false,
                      canAddSale: false,
                      canSeeMembers: false,
                      canSeeReports: false,
                      canCreateCampaign: false,
                      canEditPointRules: false,
                      canManageStaff: false,
                      canAddBalance: false,
                      canRemoveBalance: false,
                      canGiveManualBonus: false,
                      canResetCustomerPassword: false,
                      createdAt: DateTime.now(),
                    ).roleText,
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) applyRoleDefaults(value);
              },
            ),
            const SizedBox(height: 12),
            permissionTile(
              'QR okutabilir',
              canScanQr,
              (v) => setState(() => canScanQr = v),
            ),
            permissionTile(
              'Satış girebilir',
              canAddSale,
              (v) => setState(() => canAddSale = v),
            ),
            permissionTile(
              'Müşterileri görebilir',
              canSeeMembers,
              (v) => setState(() => canSeeMembers = v),
            ),
            permissionTile(
              'Raporları görebilir',
              canSeeReports,
              (v) => setState(() => canSeeReports = v),
            ),
            permissionTile(
              'Kampanya oluşturabilir',
              canCreateCampaign,
              (v) => setState(() => canCreateCampaign = v),
            ),
            permissionTile(
              'Puan/TL kuralı düzenleyebilir',
              canEditPointRules,
              (v) => setState(() => canEditPointRules = v),
            ),
            permissionTile(
              'Personel yönetebilir',
              canManageStaff,
              (v) => setState(() => canManageStaff = v),
            ),
            permissionTile(
              'TL ekleyebilir',
              canAddBalance,
              (v) => setState(() => canAddBalance = v),
            ),
            permissionTile(
              'TL düşebilir',
              canRemoveBalance,
              (v) => setState(() => canRemoveBalance = v),
            ),
            permissionTile(
              'Manuel bonus verebilir',
              canGiveManualBonus,
              (v) => setState(() => canGiveManualBonus = v),
            ),
            permissionTile(
              'Müşteri şifresi sıfırlayabilir',
              canResetCustomerPassword,
              (v) => setState(() => canResetCustomerPassword = v),
            ),
            SwitchListTile(
              value: isActive,
              onChanged: (v) => setState(() => isActive = v),
              title: const Text('Aktif'),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: isSaving ? null : saveStaff,
                child: Text(
                  isSaving
                      ? 'Kaydediliyor...'
                      : isEdit
                      ? 'Güncelle'
                      : 'Kaydet',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
