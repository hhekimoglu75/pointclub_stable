import 'package:flutter/material.dart';
import '../../models/business.dart';
import '../../services/business_service.dart';
import 'business_detail_screen.dart';

class BusinessAdminsScreen extends StatelessWidget {
  const BusinessAdminsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('İşletme Yetkilileri'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Business>>(
        stream: BusinessService.watchAllBusinesses(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Yetkililer yüklenemedi'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final businesses = snapshot.data!;

          if (businesses.isEmpty) {
            return const Center(child: Text('Henüz işletme yok'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: businesses.length,
            itemBuilder: (context, index) {
              final business = businesses[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(18),
                  leading: CircleAvatar(
                    backgroundColor:
                        business.isActive ? Colors.green : Colors.red,
                    child: const Icon(Icons.admin_panel_settings,
                        color: Colors.white),
                  ),
                  title: Text(
                    business.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Yetkili: ${business.ownerName}\n'
                    'Admin E-posta: ${business.adminEmail}\n'
                    'Admin Şifre: ${business.adminPassword}\n'
                    'Durum: ${business.isActive ? "Aktif" : "Pasif"}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BusinessDetailScreen(
                          business: business,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}