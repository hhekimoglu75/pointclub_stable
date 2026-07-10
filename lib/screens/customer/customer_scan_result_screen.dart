import 'dart:convert';

import 'package:flutter/material.dart';

import '../../models/business.dart';
import '../../services/business_service.dart';
import 'customer_register_screen.dart';
import 'customer_login_screen.dart';

class CustomerScanResultScreen extends StatefulWidget {
  final String qrData;

  const CustomerScanResultScreen({super.key, required this.qrData});

  @override
  State<CustomerScanResultScreen> createState() =>
      _CustomerScanResultScreenState();
}

class _CustomerScanResultScreenState extends State<CustomerScanResultScreen> {
  bool isLoading = true;
  Business? business;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    findBusinessFromQr();
  }

  String extractBusinessCode(String qrData) {
    try {
      final decoded = jsonDecode(qrData);

      if (decoded is Map<String, dynamic>) {
        final type = decoded['type']?.toString();
        final businessCode = decoded['businessCode']?.toString();

        if (type == 'business' && businessCode != null) {
          return businessCode.trim();
        }
      }
    } catch (_) {
      // Non-JSON QR payloads are handled by the legacy formats below.
    }

    if (qrData.startsWith('POINTCLUB_BUSINESS:')) {
      return qrData.replaceFirst('POINTCLUB_BUSINESS:', '').trim();
    }

    if (qrData.contains('/join/')) {
      return qrData.split('/join/').last.trim();
    }

    return qrData.trim();
  }

  Future<void> findBusinessFromQr() async {
    final code = extractBusinessCode(widget.qrData).toUpperCase();

    final foundBusiness = await BusinessService.findByCode(code);

    if (!mounted) return;

    if (foundBusiness == null) {
      setState(() {
        isLoading = false;
        errorMessage = 'İşletme bulunamadı: $code';
      });
      return;
    }

    if (!foundBusiness.isActive) {
      setState(() {
        isLoading = false;
        errorMessage = 'Bu işletme şu anda aktif değil';
      });
      return;
    }

    setState(() {
      business = foundBusiness;
      isLoading = false;
    });
  }

  void openRegister() {
    if (business == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CustomerRegisterScreen(business: business!),
      ),
    );
  }

  void openLogin() {
    if (business == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CustomerLoginScreen(business: business!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('PointClub Katılım'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 440),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: isLoading
                ? const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 20),
                      Text('İşletme kontrol ediliyor...'),
                    ],
                  )
                : errorMessage != null
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 70,
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'QR okunamadı',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.verified, color: Colors.green, size: 76),
                      const SizedBox(height: 18),
                      Text(
                        business!.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'İşletme Kodu: ${business!.code}',
                        style: const TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Bu işletmenin PointClub üyeliğine katılabilir veya mevcut hesabınızla giriş yapabilirsiniz.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54, fontSize: 15),
                      ),
                      const SizedBox(height: 28),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton.icon(
                          onPressed: openRegister,
                          icon: const Icon(Icons.person_add),
                          label: const Text('Yeni Üyelik Oluştur'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: OutlinedButton.icon(
                          onPressed: openLogin,
                          icon: const Icon(Icons.login),
                          label: const Text('Zaten Üyeyim'),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
