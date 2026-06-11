import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../models/business.dart';

class BusinessQrScreen extends StatelessWidget {
  final Business business;

  const BusinessQrScreen({
    super.key,
    required this.business,
  });

  @override
  Widget build(BuildContext context) {
    final qrData = jsonEncode({
      'type': 'business',
      'businessId': business.id,
      'businessCode': business.code,
      'businessName': business.name,
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('İşletme QR Kodu'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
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
                  Icons.qr_code_2,
                  size: 78,
                  color: Colors.deepPurple,
                ),
                const SizedBox(height: 18),
                Text(
                  business.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Kod: ${business.code}',
                  style: const TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 28),
                QrImageView(
                  data: qrData,
                  version: QrVersions.auto,
                  size: 260,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Müşteri bu QR kodu okutarak işletmeye bağlanabilir.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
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
