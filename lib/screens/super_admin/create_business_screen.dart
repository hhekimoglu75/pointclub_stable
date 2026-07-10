import 'package:flutter/material.dart';
import '../../models/business.dart';
import '../../services/business_service.dart';
import '../../services/password_hash_service.dart';

class CreateBusinessScreen extends StatefulWidget {
  const CreateBusinessScreen({super.key});

  @override
  State<CreateBusinessScreen> createState() => _CreateBusinessScreenState();
}

class _CreateBusinessScreenState extends State<CreateBusinessScreen> {
  final businessNameController = TextEditingController();
  final businessCodeController = TextEditingController();
  final ownerNameController = TextEditingController();

  final countryCodeController = TextEditingController(text: '90');
  final phoneController = TextEditingController();

  final emailController = TextEditingController();
  final addressController = TextEditingController();

  final adminUsernameController = TextEditingController();
  final adminEmailController = TextEditingController();
  final adminPasswordController = TextEditingController();
  final adminPasswordAgainController = TextEditingController();

  final contractAmountController = TextEditingController();
  final contractNoteController = TextEditingController();

  String selectedBusinessType = 'restaurant';
  String selectedCurrency = 'TRY';
  String selectedContractStatus = 'active';

  DateTime contractStartDate = DateTime.now();
  DateTime contractEndDate = DateTime.now().add(const Duration(days: 365));

  bool isActive = true;
  bool showPassword = false;
  bool showPasswordAgain = false;
  bool isSaving = false;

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

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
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

  Future<void> saveBusiness() async {
    final businessName = businessNameController.text.trim();
    final businessCode = businessCodeController.text.trim().toUpperCase();
    final ownerName = ownerNameController.text.trim();

    final phoneText = phoneController.text.trim();
    final phone = phoneText.isEmpty
        ? ''
        : '+${countryCodeController.text.trim()} $phoneText';

    final email = emailController.text.trim();
    final address = addressController.text.trim();

    final adminUsername = adminUsernameController.text.trim();
    final adminPassword = adminPasswordController.text.trim();
    final adminPasswordAgain = adminPasswordAgainController.text.trim();

    final contractAmountText = contractAmountController.text.trim();
    final contractAmount = contractAmountText.isEmpty
        ? 0.0
        : double.tryParse(contractAmountText.replaceAll(',', '.'));

    if (businessName.isEmpty ||
        businessCode.isEmpty ||
        ownerName.isEmpty ||
        address.isEmpty ||
        adminUsername.isEmpty ||
        adminPassword.isEmpty ||
        adminPasswordAgain.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen zorunlu alanları doldurun')),
      );
      return;
    }

    if (phoneText.isNotEmpty && !isValidPhone(phoneText)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Telefon 10 haneli olmalı')));
      return;
    }

    if (email.isNotEmpty && !isValidEmail(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('İşletme e-posta adresi geçersiz')),
      );
      return;
    }

    if (adminPassword != adminPasswordAgain) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Admin şifreleri eşleşmiyor')),
      );
      return;
    }

    if (contractAmount == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Sözleşme tutarı geçersiz')));
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final existingBusiness = await BusinessService.findByCode(businessCode);

      if (!mounted) return;

      if (existingBusiness != null) {
        setState(() {
          isSaving = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bu işletme kodu zaten kullanılıyor')),
        );
        return;
      }

      final business = Business(
        id: 'BUS-${DateTime.now().millisecondsSinceEpoch}',
        name: businessName,
        businessType: selectedBusinessType,
        code: businessCode,
        logoUrl: '',
        address: address,
        phone: phone,
        email: email,
        ownerName: ownerName,
        adminEmail: email,
        adminUsername: adminUsername,
        adminPassword: PasswordHashService.hash(adminPassword),
        pointRate: 1.0,
        welcomeBonus: 100,
        birthdayBonus: 250,
        contractAmount: contractAmount,
        contractCurrency: selectedCurrency,
        contractStartDate: contractStartDate,
        contractEndDate: contractEndDate,
        contractStatus: selectedContractStatus,
        contractNote: contractNoteController.text.trim(),
        isActive: isActive,
      );

      await BusinessService.addBusiness(business);

      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$businessName kaydedildi')));

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('İşletme kaydedilemedi: $e')));
    }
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
    adminUsernameController.dispose();
    adminEmailController.dispose();
    adminPasswordController.dispose();
    adminPasswordAgainController.dispose();
    contractAmountController.dispose();
    contractNoteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('Yeni İşletme Oluştur'),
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
            decoration: const InputDecoration(
              labelText: 'İşletme Kodu',
              hintText: 'Örn: SALUTE',
            ),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: ownerNameController,
            decoration: const InputDecoration(
              labelText: 'Yetkili / İşletme Sahibi',
            ),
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
                    labelText: 'Telefon (İsteğe Bağlı)',
                    hintText: '5** *** ** **',
                    helperText: 'İsteğe bağlı, 10 hane, başında 0 olmadan',
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'İşletme E-posta (İsteğe Bağlı)',
            ),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: addressController,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Adres'),
          ),

          const SizedBox(height: 28),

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
                    hintText: 'Boş bırakılabilir',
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
              DropdownMenuItem(value: 'cancelled', child: Text('İptal')),
              DropdownMenuItem(value: 'expired', child: Text('Süresi Doldu')),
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

          const SizedBox(height: 16),

          TextField(
            controller: contractNoteController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Sözleşme Notu',
              hintText: 'Ödeme planı, özel şartlar vb.',
            ),
          ),

          const SizedBox(height: 28),

          const Text(
            'İşletme Admin Hesabı',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: adminUsernameController,
            decoration: const InputDecoration(
              labelText: 'Kullanıcı Adı',
              hintText: 'Örn: salute veya lotusspa',
            ),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: adminPasswordController,
            obscureText: !showPassword,
            decoration: InputDecoration(
              labelText: 'Admin Şifre',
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

          const SizedBox(height: 16),

          TextField(
            controller: adminPasswordAgainController,
            obscureText: !showPasswordAgain,
            decoration: InputDecoration(
              labelText: 'Admin Şifre Tekrar',
              suffixIcon: IconButton(
                icon: Icon(
                  showPasswordAgain ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () {
                  setState(() {
                    showPasswordAgain = !showPasswordAgain;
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
              onPressed: isSaving ? null : saveBusiness,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
              child: Text(
                isSaving ? 'Kaydediliyor...' : 'İşletmeyi Oluştur',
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
