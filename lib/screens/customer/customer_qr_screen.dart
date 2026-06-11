import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../models/business.dart';
import '../../models/customer.dart';

class CustomerQrScreen extends StatelessWidget {
  final Business business;
  final Customer customer;

  const CustomerQrScreen({
    super.key,
    required this.business,
    required this.customer,
  });

  @override
  Widget build(BuildContext context) {
    final qrData = jsonEncode({
      'type': 'customer_card',
      'businessId': business.id,
      'businessCode': business.code,
      'businessName': business.name,
      'customerId': customer.id,
      'authId': customer.authId,
      'customerName': customer.fullName,
      'phone': customer.phone,
      'email': customer.email,
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Kartım'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            margin: const EdgeInsets.all(24),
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
                  Icons.qr_code_2,
                  size: 80,
                  color: Colors.deepPurple,
                ),

                const SizedBox(height: 20),

                Text(
                  business.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  customer.fullName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  customer.phone,
                  style: const TextStyle(color: Colors.black54),
                ),

                const SizedBox(height: 30),

                QrImageView(
                  data: qrData,
                  version: QrVersions.auto,
                  size: 250,
                ),

                const SizedBox(height: 24),

                const Text(
                  'Kasada bu QR kodu gösterin',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Personel QR kodu okuttuğunda müşteri hesabınız otomatik bulunacaktır.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black45),
                ),

                const SizedBox(height: 16),

                Text(
                  'Müşteri No: ${customer.id}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.black38,
                    fontSize: 12,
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
