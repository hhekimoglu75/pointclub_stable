import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class BusinessQrScannerScreen extends StatefulWidget {
  const BusinessQrScannerScreen({super.key});

  @override
  State<BusinessQrScannerScreen> createState() =>
      _BusinessQrScannerScreenState();
}

class _BusinessQrScannerScreenState extends State<BusinessQrScannerScreen> {
  bool scanned = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('İşletme QR Tara'),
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
