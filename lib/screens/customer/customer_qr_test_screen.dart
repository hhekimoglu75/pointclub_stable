import 'package:flutter/material.dart';
import 'customer_scan_result_screen.dart';

class CustomerQrTestScreen extends StatelessWidget {
  const CustomerQrTestScreen({super.key});

  void openBusinessQr(BuildContext context, String code) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CustomerScanResultScreen(
          qrData: 'POINTCLUB_BUSINESS:$code',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('Müşteri QR Test'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 430),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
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
                  'Müşteri QR Test',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Store yayınına çıkmadan önce müşteri QR okutma akışını buradan test edeceğiz.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 28),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: () => openBusinessQr(context, 'SALUTE'),
                    icon: const Icon(Icons.store),
                    label: const Text('SALUTE QR Okut'),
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
                    onPressed: () => openBusinessQr(context, 'DEMO'),
                    icon: const Icon(Icons.storefront),
                    label: const Text('DEMO QR Okut'),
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