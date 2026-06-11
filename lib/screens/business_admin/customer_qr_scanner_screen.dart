import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class CustomerQrScannerScreen extends StatefulWidget {
  const CustomerQrScannerScreen({super.key});

  @override
  State<CustomerQrScannerScreen> createState() =>
      _CustomerQrScannerScreenState();
}

class _CustomerQrScannerScreenState extends State<CustomerQrScannerScreen> {
  bool scanned = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Müşteri QR Okut'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: MobileScanner(
        onDetect: (capture) {
          if (scanned) return;

          final barcode = capture.barcodes.firstOrNull;
          final value = barcode?.rawValue;

          if (value == null || value.isEmpty) return;

          scanned = true;
          Navigator.pop(context, value);
        },
      ),
    );
  }
}
