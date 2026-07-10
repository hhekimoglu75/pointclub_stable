import 'package:flutter/material.dart';

import '../../models/business.dart';
import '../../services/business_service.dart';
import '../../utils/camera_access.dart';
import '../staff_admin_entry_screen.dart';
import 'business_qr_scanner_screen.dart';
import 'customer_login_screen.dart';
import 'customer_scan_result_screen.dart';

class CustomerJoinScreen extends StatefulWidget {
  const CustomerJoinScreen({super.key});

  @override
  State<CustomerJoinScreen> createState() => _CustomerJoinScreenState();
}

class _CustomerJoinScreenState extends State<CustomerJoinScreen> {
  final TextEditingController codeController = TextEditingController();

  bool isLoading = false;

  Future<void> openBusiness(String code) async {
    final cleanCode = code.trim().toUpperCase();

    if (cleanCode.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('İşletme kodu giriniz')));
      return;
    }

    setState(() {
      isLoading = true;
    });

    final Business? business = await BusinessService.findByCode(cleanCode);

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    if (business == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('İşletme kodu bulunamadı')));
      return;
    }

    if (!business.isActive) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bu işletme şu anda aktif değil')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CustomerLoginScreen(business: business),
      ),
    );
  }

  Future<void> scanQr() async {
    if (!await confirmCameraAccess(context)) return;
    if (!mounted) return;

    final qrData = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const BusinessQrScannerScreen()),
    );

    if (qrData == null || qrData.isEmpty || !mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CustomerScanResultScreen(qrData: qrData),
      ),
    );
  }

  @override
  void dispose() {
    codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Center(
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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.qr_code_scanner,
                  size: 78,
                  color: Colors.deepPurple,
                ),
                const SizedBox(height: 20),
                const Text(
                  'İşletmeye Katıl',
                  style: TextStyle(fontSize: 31, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Restorandaki QR kodu tarayın veya size verilen işletme kodunu girin.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: Colors.black54),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: ElevatedButton.icon(
                    onPressed: isLoading ? null : scanQr,
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text(
                      'QR / Barkod Tara',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(child: Divider(color: Colors.grey.shade300)),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'veya',
                        style: TextStyle(color: Colors.black45),
                      ),
                    ),
                    Expanded(child: Divider(color: Colors.grey.shade300)),
                  ],
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: codeController,
                  textCapitalization: TextCapitalization.characters,
                  onChanged: (value) {
                    final upper = value.toUpperCase();
                    if (value != upper) {
                      codeController.value = TextEditingValue(
                        text: upper,
                        selection: TextSelection.collapsed(
                          offset: upper.length,
                        ),
                      );
                    }
                  },
                  decoration: InputDecoration(
                    labelText: 'İşletme Kodu',
                    hintText: 'SALUTE',
                    prefixIcon: const Icon(Icons.storefront),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: OutlinedButton(
                    onPressed: isLoading
                        ? null
                        : () => openBusiness(codeController.text),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.deepPurple,
                      side: const BorderSide(
                        color: Colors.deepPurple,
                        width: 1.4,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Text(
                      isLoading
                          ? 'Kontrol Ediliyor...'
                          : 'İşletme Koduyla Devam Et',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const StaffAdminEntryScreen(),
                      ),
                    );
                  },
                  child: const Text('İşletme / yönetici girişi'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
