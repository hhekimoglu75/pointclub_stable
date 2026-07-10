import 'package:flutter/material.dart';
import '../../models/business.dart';
import '../../services/business_service.dart';
import '../../services/password_hash_service.dart';
import 'business_logo_screen.dart';
import '../business_admin/point_rules_screen.dart';
import '../business_admin/campaigns_screen.dart';
import '../business_admin/campaign_products_screen.dart';
import '../business_admin/reward_catalog_screen.dart';

class BusinessDetailScreen extends StatefulWidget {
  final Business business;

  const BusinessDetailScreen({super.key, required this.business});

  @override
  State<BusinessDetailScreen> createState() => _BusinessDetailScreenState();
}

class _BusinessDetailScreenState extends State<BusinessDetailScreen> {
  late TextEditingController businessNameController;
  late TextEditingController businessCodeController;
  late TextEditingController ownerNameController;
  late TextEditingController countryCodeController;
  late TextEditingController phoneController;
  late TextEditingController emailController;
  late TextEditingController addressController;
  late TextEditingController adminEmailController;
  late TextEditingController adminPasswordController;
  late TextEditingController contractAmountController;
  late TextEditingController contractNoteController;

  late String selectedBusinessType;
  late String selectedCurrency;
  late String selectedContractStatus;
  late DateTime contractStartDate;
  late DateTime contractEndDate;

  late bool isActive;
  bool isSaving = false;
  bool showPassword = false;

  bool isValidEmail(String email) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  }

  String onlyDigits(String value) {
    return value.replaceAll(RegExp(r'[^0-9]'), '');
  }

  String formatPhone(String value) {
    final digits = onlyDigits(value);
    final buffer = StringBuffer();

    for (int i = 0; i < digits.length && i < 10; i++) {
      if (i == 3 || i == 6 || i == 8) buffer.write(' ');
      buffer.write(digits[i]);
    }

    return buffer.toString();
  }

  bool isValidPhone(String phone) {
    return onlyDigits(phone).length == 10;
  }

  String extractCountryCode(String phone) {
    final cleaned = phone.trim();

    if (!cleaned.startsWith('+')) {
      return '90';
    }

    final parts = cleaned.split(' ');
    if (parts.isEmpty) return '90';

    return parts.first.replaceAll('+', '');
  }

  String extractPhoneWithoutCountry(String phone) {
    final cleaned = phone.trim();

    if (!cleaned.startsWith('+')) {
      return formatPhone(cleaned);
    }

    final parts = cleaned.split(' ');
    if (parts.length <= 1) return '';

    parts.removeAt(0);
    return formatPhone(parts.join(' '));
  }

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  String contractStatusText(String status) {
    switch (status) {
      case 'active':
        return 'Aktif';
      case 'expired':
        return 'Süresi Doldu';
      case 'cancelled':
        return 'İptal';
      default:
        return status;
    }
  }

  Future<void> selectStartDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: contractStartDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2100),
    );

    if (selected != null) {
      setState(() {
        contractStartDate = selected;

        if (contractEndDate.isBefore(contractStartDate)) {
          contractEndDate = contractStartDate.add(const Duration(days: 365));
        }
      });
    }
  }

  Future<void> selectEndDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: contractEndDate,
      firstDate: contractStartDate,
      lastDate: DateTime(2100),
    );

    if (selected != null) {
      setState(() {
        contractEndDate = selected;
      });
    }
  }

  @override
  void initState() {
    super.initState();

    businessNameController = TextEditingController(text: widget.business.name);
    businessCodeController = TextEditingController(text: widget.business.code);
    ownerNameController = TextEditingController(
      text: widget.business.ownerName,
    );

    countryCodeController = TextEditingController(
      text: extractCountryCode(widget.business.phone),
    );

    phoneController = TextEditingController(
      text: extractPhoneWithoutCountry(widget.business.phone),
    );

    emailController = TextEditingController(text: widget.business.email);
    addressController = TextEditingController(text: widget.business.address);

    adminEmailController = TextEditingController(
      text: widget.business.adminEmail,
    );

    adminPasswordController = TextEditingController();

    contractAmountController = TextEditingController(
      text: widget.business.contractAmount.toString(),
    );

    contractNoteController = TextEditingController(
      text: widget.business.contractNote,
    );

    selectedBusinessType = widget.business.businessType;
    selectedCurrency = widget.business.contractCurrency;
    selectedContractStatus = widget.business.contractStatus;
    contractStartDate = widget.business.contractStartDate;
    contractEndDate = widget.business.contractEndDate;

    isActive = widget.business.isActive;
  }

  Future<void> saveChanges() async {
    final businessName = businessNameController.text.trim();
    final businessCode = businessCodeController.text.trim().toUpperCase();
    final ownerName = ownerNameController.text.trim();

    final countryCode = countryCodeController.text.trim();
    final phoneText = phoneController.text.trim();
    final email = emailController.text.trim();
    final address = addressController.text.trim();

    final adminEmail = adminEmailController.text.trim();
    final newAdminPassword = adminPasswordController.text.trim();

    final contractAmountText = contractAmountController.text.trim();
    final contractAmount = contractAmountText.isEmpty
        ? 0.0
        : double.tryParse(contractAmountText.replaceAll(',', '.'));

    if (businessName.isEmpty ||
        businessCode.isEmpty ||
        ownerName.isEmpty ||
        countryCode.isEmpty ||
        phoneText.isEmpty ||
        email.isEmpty ||
        address.isEmpty ||
        adminEmail.isEmpty ||
        contractAmount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen zorunlu alanları doldurun')),
      );
      return;
    }

    if (!isValidPhone(phoneText)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Telefon 10 haneli olmalı')));
      return;
    }

    if (!isValidEmail(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('İşletme e-posta adresi geçersiz')),
      );
      return;
    }

    if (!isValidEmail(adminEmail)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Admin e-posta adresi geçersiz')),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    final updatedBusiness = widget.business.copyWith(
      name: businessName,
      businessType: selectedBusinessType,
      code: businessCode,
      ownerName: ownerName,
      phone: '+$countryCode $phoneText',
      email: email,
      address: address,
      adminEmail: adminEmail,
      adminPassword: newAdminPassword.isEmpty
          ? widget.business.adminPassword
          : PasswordHashService.hash(newAdminPassword),
      contractAmount: contractAmount,
      contractCurrency: selectedCurrency,
      contractStartDate: contractStartDate,
      contractEndDate: contractEndDate,
      contractStatus: selectedContractStatus,
      contractNote: contractNoteController.text.trim(),
      isActive: isActive,
    );

    await BusinessService.updateBusiness(updatedBusiness);

    if (!mounted) return;

    setState(() {
      isSaving = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('İşletme sözleşme bilgileri güncellendi')),
    );

    Navigator.pop(context);
  }

  @override
  void dispose() {
    businessNameController.dispose();
    businessCodeController.dispose();
    ownerNameController.dispose();
    countryCodeController.dispose();
    phoneController.dispose();
    emailController.dispose();
    addressController.dispose();
    adminEmailController.dispose();
    adminPasswordController.dispose();
    contractAmountController.dispose();
    contractNoteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final daysLeft = contractEndDate.difference(DateTime.now()).inDays;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: Text(widget.business.name),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'İşletme Bilgileri',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),

          AdminDetailCard(
            icon: Icons.image,
            title: 'İşletme Logosu',
            subtitle: 'Logo yükle; işletme ve müşteri ekranlarında görünsün.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BusinessLogoScreen(business: widget.business),
                ),
              );
            },
          ),

          const SizedBox(height: 16),

          const SizedBox(height: 20),

          TextField(
            controller: businessNameController,
            decoration: const InputDecoration(labelText: 'İşletme Adı'),
          ),

          const SizedBox(height: 16),

          DropdownButtonFormField<String>(
            initialValue: selectedBusinessType,
            decoration: const InputDecoration(labelText: 'İşletme Türü'),
            items: const [
              DropdownMenuItem(value: 'restaurant', child: Text('Restoran')),
              DropdownMenuItem(value: 'spa', child: Text('SPA')),
              DropdownMenuItem(
                value: 'beauty',
                child: Text('Güzellik Merkezi'),
              ),
              DropdownMenuItem(value: 'hairdresser', child: Text('Kuaför')),
              DropdownMenuItem(value: 'cafe', child: Text('Kafe')),
              DropdownMenuItem(value: 'other', child: Text('Diğer')),
            ],
            onChanged: (value) {
              if (value == null) return;
              setState(() {
                selectedBusinessType = value;
              });
            },
          ),

          const SizedBox(height: 16),

          TextField(
            controller: businessCodeController,
            textCapitalization: TextCapitalization.characters,
            onChanged: (value) {
              final upper = value.toUpperCase();

              if (value != upper) {
                businessCodeController.value = TextEditingValue(
                  text: upper,
                  selection: TextSelection.collapsed(offset: upper.length),
                );
              }
            },
            decoration: const InputDecoration(labelText: 'İşletme Kodu'),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: ownerNameController,
            decoration: const InputDecoration(labelText: 'Yetkili Adı'),
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              SizedBox(
                width: 90,
                child: TextField(
                  controller: countryCodeController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Ülke',
                    prefixText: '+',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  onChanged: (value) {
                    final formatted = formatPhone(value);

                    phoneController.value = TextEditingValue(
                      text: formatted,
                      selection: TextSelection.collapsed(
                        offset: formatted.length,
                      ),
                    );
                  },
                  decoration: const InputDecoration(
                    labelText: 'Telefon',
                    hintText: '5** *** ** **',
                    helperText: '10 hane, başında 0 olmadan',
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'İşletme E-posta'),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: addressController,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Adres'),
          ),

          const SizedBox(height: 28),

          const SizedBox(height: 28),

          const Text(
            'İşletme Tanımlamaları',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          AdminDetailCard(
            icon: Icons.settings,
            title: 'Puan / TL Kazanım Ayarları',
            subtitle: 'Bu işletmeye özel TL kazanım kurallarını tanımla.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PointRulesScreen(business: widget.business),
                ),
              );
            },
          ),

          AdminDetailCard(
            icon: Icons.card_giftcard,
            title: 'Kampanyalar',
            subtitle: 'Kampanyaları ana admin olarak tanımla ve yönet.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CampaignsScreen(business: widget.business),
                ),
              );
            },
          ),

          AdminDetailCard(
            icon: Icons.local_offer,
            title: 'Kampanyalı Ürün / Hizmet',
            subtitle:
                'Restoran, SPA veya diğer işletme türüne göre tanımlamalar.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      CampaignProductsScreen(business: widget.business),
                ),
              );
            },
          ),

          AdminDetailCard(
            icon: Icons.redeem,
            title: 'Ödül Kataloğu',
            subtitle: 'Müşterilerin kullanabileceği hediyeleri tanımla.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      RewardCatalogScreen(business: widget.business),
                ),
              );
            },
          ),

          const Text(
            'Sözleşme Bilgileri (İsteğe Bağlı)',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: contractAmountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Sözleşme Tutarı (İsteğe Bağlı)',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 110,
                child: DropdownButtonFormField<String>(
                  initialValue: selectedCurrency,
                  decoration: const InputDecoration(labelText: 'Para'),
                  items: const [
                    DropdownMenuItem(value: 'TRY', child: Text('TRY')),
                    DropdownMenuItem(value: 'EUR', child: Text('EUR')),
                    DropdownMenuItem(value: 'USD', child: Text('USD')),
                  ],
                  onChanged: (value) {
                    if (value == null) return;

                    setState(() {
                      selectedCurrency = value;
                    });
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          DropdownButtonFormField<String>(
            initialValue: selectedContractStatus,
            decoration: const InputDecoration(labelText: 'Sözleşme Durumu'),
            items: const [
              DropdownMenuItem(value: 'active', child: Text('Aktif')),
              DropdownMenuItem(value: 'expired', child: Text('Süresi Doldu')),
              DropdownMenuItem(value: 'cancelled', child: Text('İptal')),
            ],
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                selectedContractStatus = value;
              });
            },
          ),

          const SizedBox(height: 16),

          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.date_range, color: Colors.deepPurple),
            title: const Text('Sözleşme Başlangıç Tarihi'),
            subtitle: Text(formatDate(contractStartDate)),
            trailing: const Icon(Icons.chevron_right),
            onTap: selectStartDate,
          ),

          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(
              Icons.event_available,
              color: Colors.deepPurple,
            ),
            title: const Text('Sözleşme Bitiş Tarihi'),
            subtitle: Text(formatDate(contractEndDate)),
            trailing: const Icon(Icons.chevron_right),
            onTap: selectEndDate,
          ),

          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: daysLeft <= 30
                  ? Colors.orange.shade50
                  : Colors.green.shade50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: daysLeft <= 30 ? Colors.orange : Colors.green,
              ),
            ),
            child: Text(
              daysLeft < 0
                  ? 'Sözleşme süresi doldu.'
                  : daysLeft <= 30
                  ? 'Uyarı: Sözleşmenin bitmesine $daysLeft gün kaldı.'
                  : 'Sözleşme aktif. Bitmesine $daysLeft gün var.',
              style: TextStyle(
                color: daysLeft <= 30
                    ? Colors.orange.shade900
                    : Colors.green.shade900,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: contractNoteController,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Sözleşme Notu'),
          ),

          const SizedBox(height: 28),

          const Text(
            'İşletme Admin Hesabı',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: adminEmailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Admin E-posta'),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: adminPasswordController,
            obscureText: !showPassword,
            decoration: InputDecoration(
              labelText: 'Yeni Admin Şifre (boş bırakılırsa değişmez)',
              suffixIcon: IconButton(
                icon: Icon(
                  showPassword ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () {
                  setState(() {
                    showPassword = !showPassword;
                  });
                },
              ),
            ),
          ),

          const SizedBox(height: 24),

          SwitchListTile(
            value: isActive,
            onChanged: (value) {
              setState(() {
                isActive = value;
              });
            },
            title: const Text('İşletme Aktif'),
            subtitle: const Text('Pasif olursa işletme paneli kullanılamaz'),
          ),

          const SizedBox(height: 24),

          SizedBox(
            height: 55,
            child: ElevatedButton(
              onPressed: isSaving ? null : saveChanges,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
              child: Text(
                isSaving ? 'Kaydediliyor...' : 'Değişiklikleri Kaydet',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AdminDetailCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const AdminDetailCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: Colors.deepPurple,
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
