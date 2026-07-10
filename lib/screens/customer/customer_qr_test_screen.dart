import 'package:flutter/material.dart';

import '../../models/business.dart';
import '../../services/business_service.dart';
import 'customer_scan_result_screen.dart';

class CustomerQrTestScreen extends StatelessWidget {
  const CustomerQrTestScreen({super.key});

  void openBusinessQr(BuildContext context, String code) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            CustomerScanResultScreen(qrData: 'POINTCLUB_BUSINESS:$code'),
      ),
    );
  }

  Widget logo(Business business) {
    if (business.logoUrl.isEmpty) {
      return const CircleAvatar(
        backgroundColor: Colors.deepPurple,
        child: Icon(Icons.store, color: Colors.white),
      );
    }

    return CircleAvatar(
      backgroundImage: NetworkImage(business.logoUrl),
      backgroundColor: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('QR Kodunu Okut'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Business>>(
        stream: BusinessService.watchActiveBusinesses(),
        builder: (context, snapshot) {
          final businesses = snapshot.data ?? [];

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.qr_code_scanner,
                      size: 80,
                      color: Colors.deepPurple,
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'QR Kodunu Tara',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'İşletmenin QR kodunu okutarak müşteri panelinize giriş yapabilirsiniz.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('QR Kodunu Tara'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Test Modu - Kayıtlı İşletmeler',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              if (!snapshot.hasData)
                const Center(child: CircularProgressIndicator())
              else if (businesses.isEmpty)
                const Text('Kayıtlı aktif işletme bulunamadı.')
              else
                ...businesses.map(
                  (business) => Card(
                    child: ListTile(
                      leading: logo(business),
                      title: Text(
                        business.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(business.businessType.toUpperCase()),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => openBusinessQr(context, business.code),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
