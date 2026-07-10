import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/business.dart';
import '../../models/customer.dart';
import '../../services/customer_service.dart';
import '../legal/legal_document_screen.dart';
import 'customer_main_screen.dart';

class CustomerRegisterScreen extends StatefulWidget {
  final Business business;

  const CustomerRegisterScreen({super.key, required this.business});

  @override
  State<CustomerRegisterScreen> createState() => _CustomerRegisterScreenState();
}

class _CustomerRegisterScreenState extends State<CustomerRegisterScreen> {
  final fullNameController = TextEditingController();
  final countryCodeController = TextEditingController(text: '90');
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final birthDateController = TextEditingController();
  final passwordController = TextEditingController();
  final passwordAgainController = TextEditingController();

  bool showPassword = false;
  bool showPasswordAgain = false;
  bool isSaving = false;
  bool acceptedTerms = false;

  String lastValidBirthDate = '';

  String? fullNameError;
  String? phoneError;
  String? emailError;
  String? birthDateError;
  String? passwordError;
  String? passwordAgainError;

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

  bool isValidEmail(String email) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  }

  bool isValidBirthDigits(String digits) {
    if (digits.isEmpty) return true;

    if (digits.isNotEmpty) {
      if (!['0', '1', '2', '3'].contains(digits[0])) return false;
    }

    if (digits.length >= 2) {
      final day = int.tryParse(digits.substring(0, 2));
      if (day == null || day < 1 || day > 31) return false;
    }

    if (digits.length >= 3) {
      if (!['0', '1'].contains(digits[2])) return false;
    }

    if (digits.length >= 4) {
      final month = int.tryParse(digits.substring(2, 4));
      if (month == null || month < 1 || month > 12) return false;
    }

    if (digits.length >= 5) {
      if (!['1', '2'].contains(digits[4])) return false;
    }

    if (digits.length >= 6) {
      final y1 = digits[4];
      final y2 = digits[5];

      if (y1 == '1' && y2 != '9') return false;
      if (y1 == '2' && y2 != '0') return false;
    }

    return true;
  }

  String formatBirthDate(String digits) {
    final buffer = StringBuffer();

    for (int i = 0; i < digits.length && i < 8; i++) {
      if (i == 2 || i == 4) buffer.write('.');
      buffer.write(digits[i]);
    }

    return buffer.toString();
  }

  void handleBirthDateChanged(String value) {
    final digits = onlyDigits(value);

    if (digits.length > 8 || !isValidBirthDigits(digits)) {
      birthDateController.value = TextEditingValue(
        text: lastValidBirthDate,
        selection: TextSelection.collapsed(offset: lastValidBirthDate.length),
      );
      return;
    }

    final formatted = formatBirthDate(digits);
    lastValidBirthDate = formatted;

    birthDateController.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  DateTime? parseBirthDate(String value) {
    if (value.length != 10) return null;

    final parts = value.split('.');
    if (parts.length != 3) return null;

    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);

    if (day == null || month == null || year == null) return null;
    if (year < 1900 || year > DateTime.now().year) return null;

    final date = DateTime(year, month, day);

    if (date.day != day || date.month != month || date.year != year) {
      return null;
    }

    return date;
  }

  bool validateForm() {
    final phoneDigits = onlyDigits(phoneController.text);
    final birthDate = parseBirthDate(birthDateController.text.trim());

    setState(() {
      fullNameError = fullNameController.text.trim().isEmpty
          ? 'Ad Soyad gerekli'
          : null;

      phoneError = phoneDigits.length != 10 ? 'Telefon 10 haneli olmalı' : null;

      emailError = emailController.text.trim().isEmpty
          ? 'E-posta gerekli'
          : !isValidEmail(emailController.text.trim())
          ? 'Geçerli e-posta giriniz'
          : null;

      birthDateError = birthDate == null
          ? 'Geçerli doğum tarihi giriniz'
          : null;

      passwordError = passwordController.text.length < 6
          ? 'Şifre en az 6 karakter olmalı'
          : null;

      passwordAgainError =
          passwordController.text != passwordAgainController.text
          ? 'Şifreler eşleşmiyor'
          : null;
    });

    return fullNameError == null &&
        phoneError == null &&
        emailError == null &&
        birthDateError == null &&
        passwordError == null &&
        passwordAgainError == null;
  }

  Future<void> register() async {
    if (!acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Devam etmek için gizlilik politikası ve kullanım şartlarını kabul edin'),
        ),
      );
      return;
    }

    if (!validateForm()) return;

    setState(() {
      isSaving = true;
    });

    try {
      final email = emailController.text.trim().toLowerCase();
      final existingCustomer = await CustomerService.findByEmail(email);

      if (!mounted) return;

      if (existingCustomer != null) {
        setState(() {
          isSaving = false;
          emailError = 'Bu e-posta ile kayıtlı müşteri mevcut';
        });
        return;
      }

      final birthDate = parseBirthDate(birthDateController.text.trim())!;
      final fullPhone =
          '+${countryCodeController.text.trim()} ${phoneController.text.trim()}';

      final authResult = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: email,
            password: passwordController.text.trim(),
          );

      final authUser = authResult.user;

      if (authUser == null) {
        throw Exception('Firebase kullanıcı oluşturulamadı');
      }

      final customer = Customer(
        id: 'CUST-${DateTime.now().millisecondsSinceEpoch}',
        authId: authUser.uid,
        fullName: fullNameController.text.trim(),
        phone: fullPhone,
        email: email,
        birthDate: birthDate,
        totalPoints: widget.business.welcomeBonus,
        isActive: true,
        createdAt: DateTime.now(),
      );

      await CustomerService.addCustomer(customer, widget.business.id);

      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${widget.business.name} üyeliği oluşturuldu. ${widget.business.welcomeBonus} TL eklendi.',
          ),
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              CustomerMainScreen(business: widget.business, customer: customer),
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message = 'Kayıt başarısız';

      if (e.code == 'email-already-in-use') {
        message = 'Bu e-posta Firebase üzerinde zaten kayıtlı';
      } else if (e.code == 'weak-password') {
        message = 'Şifre çok zayıf';
      } else if (e.code == 'invalid-email') {
        message = 'E-posta formatı geçersiz';
      } else {
        message = 'Kayıt başarısız: ${e.message ?? e.code}';
      }

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      if (!mounted) return;

      try {
        await FirebaseAuth.instance.currentUser?.delete();
      } catch (_) {}

      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Kayıt başarısız: $e')));
    }
  }

  @override
  void dispose() {
    fullNameController.dispose();
    countryCodeController.dispose();
    phoneController.dispose();
    emailController.dispose();
    birthDateController.dispose();
    passwordController.dispose();
    passwordAgainController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: Text('${widget.business.name} Üyelik'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.deepPurple,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.store, color: Colors.white, size: 42),
                const SizedBox(height: 14),
                Text(
                  widget.business.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'İşletme Kodu: ${widget.business.code}',
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 8),
                Text(
                  'Hoş geldin bonusu: ${widget.business.welcomeBonus} TL',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          TextField(
            controller: fullNameController,
            decoration: InputDecoration(
              labelText: 'Ad Soyad',
              prefixIcon: const Icon(Icons.person),
              errorText: fullNameError,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
              ),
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
                  decoration: InputDecoration(
                    labelText: 'Ülke',
                    prefixText: '+',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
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
                  decoration: InputDecoration(
                    labelText: 'Telefon',
                    hintText: '5** *** ** **',
                    helperText: '10 hane, başında 0 olmadan',
                    prefixIcon: const Icon(Icons.phone),
                    errorText: phoneError,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: 'E-posta',
              helperText: 'Giriş ve şifre yenileme için kullanılacak',
              prefixIcon: const Icon(Icons.email),
              errorText: emailError,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: birthDateController,
            keyboardType: TextInputType.number,
            onChanged: handleBirthDateChanged,
            decoration: InputDecoration(
              labelText: 'Doğum Tarihi',
              hintText: '01.01.1976',
              helperText: 'Gün.Ay.Yıl',
              prefixIcon: const Icon(Icons.cake),
              errorText: birthDateError,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: passwordController,
            obscureText: !showPassword,
            decoration: InputDecoration(
              labelText: 'Şifre',
              prefixIcon: const Icon(Icons.lock),
              errorText: passwordError,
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
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: passwordAgainController,
            obscureText: !showPasswordAgain,
            decoration: InputDecoration(
              labelText: 'Şifre Tekrar',
              prefixIcon: const Icon(Icons.lock_outline),
              errorText: passwordAgainError,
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
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),

          const SizedBox(height: 24),

          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: acceptedTerms,
            onChanged: isSaving
                ? null
                : (value) {
                    setState(() {
                      acceptedTerms = value ?? false;
                    });
                  },
            title: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('Okudum ve kabul ediyorum: '),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LegalDocumentScreen(
                          type: LegalDocumentType.privacy,
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    'Gizlilik Politikası',
                    style: TextStyle(
                      color: Colors.deepPurple,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
                const Text(' ve '),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LegalDocumentScreen(
                          type: LegalDocumentType.terms,
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    'Kullanım Şartları',
                    style: TextStyle(
                      color: Colors.deepPurple,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
            controlAffinity: ListTileControlAffinity.leading,
          ),

          const SizedBox(height: 16),

          SizedBox(
            height: 55,
            child: ElevatedButton(
              onPressed: isSaving ? null : register,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
              child: Text(
                isSaving ? 'Kaydediliyor...' : 'Hesap Oluştur',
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
