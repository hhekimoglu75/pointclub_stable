import 'package:flutter/material.dart';
import '../../models/business.dart';
import '../../services/business_service.dart';
import 'business_admin_dashboard_screen.dart';

class BusinessSelectScreen extends StatelessWidget {
  const BusinessSelectScreen({super.key});

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('İşletme Seç'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Business>>(
        stream: BusinessService.watchAllBusinesses(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('İşletmeler yüklenemedi'),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final businesses = snapshot.data!
              .where((business) => business.isActive)
              .toList();

          if (businesses.isEmpty) {
            return const Center(
              child: Text('Aktif işletme yok'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: businesses.length,
            itemBuilder: (context, index) {
              final business = businesses[index];

              final daysLeft = business.contractEndDate
                  .difference(DateTime.now())
                  .inDays;

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(18),
                  leading: const CircleAvatar(
                    backgroundColor: Colors.deepPurple,
                    child: Icon(
                      Icons.store,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(
                    business.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    'Kod: ${business.code}\n'
                    'Sözleşme: ${business.contractAmount.toStringAsFixed(2)} ${business.contractCurrency}\n'
                    'Bitiş: ${formatDate(business.contractEndDate)}\n'
                    'Kalan Gün: $daysLeft',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            BusinessAdminDashboardScreen(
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