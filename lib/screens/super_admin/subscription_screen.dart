import 'package:flutter/material.dart';
import '../../models/business.dart';
import '../../services/business_service.dart';
import 'business_detail_screen.dart';

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  int daysLeft(Business business) {
    return business.contractEndDate.difference(DateTime.now()).inDays;
  }

  bool isExpired(Business business) {
    return daysLeft(business) < 0 || business.contractStatus == 'expired';
  }

  bool isExpiringSoon(Business business) {
    final days = daysLeft(business);
    return days >= 0 && days <= 30 && business.contractStatus == 'active';
  }

  Color statusColor(Business business) {
    if (business.contractStatus == 'cancelled') return Colors.grey;
    if (isExpired(business)) return Colors.red;
    if (isExpiringSoon(business)) return Colors.orange;
    return Colors.green;
  }

  String statusText(Business business) {
    if (business.contractStatus == 'cancelled') return 'İptal';
    if (isExpired(business)) return 'Sözleşme Bitti';
    if (isExpiringSoon(business)) return '${daysLeft(business)} gün kaldı';
    return 'Aktif';
  }

  Widget summaryBox({
    required String title,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget businessCard(BuildContext context, Business business) {
    final color = statusColor(business);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: ListTile(
        contentPadding: const EdgeInsets.all(18),
        leading: CircleAvatar(
          backgroundColor: color,
          child: const Icon(Icons.description, color: Colors.white),
        ),
        title: Text(
          business.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Tutar: ${business.contractAmount.toStringAsFixed(2)} ${business.contractCurrency}\n'
          'Başlangıç: ${formatDate(business.contractStartDate)}\n'
          'Bitiş: ${formatDate(business.contractEndDate)}\n'
          'Durum: ${statusText(business)}',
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('Sözleşme Raporları'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Business>>(
        stream: BusinessService.watchAllBusinesses(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Sözleşmeler yüklenemedi'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final businesses = snapshot.data!;

          final expired = businesses.where(isExpired).toList();
          final expiringSoon = businesses.where(isExpiringSoon).toList();
          final active = businesses.where((b) {
            return !isExpired(b) &&
                !isExpiringSoon(b) &&
                b.contractStatus == 'active';
          }).toList();

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  summaryBox(
                    title: 'Aktif',
                    value: active.length.toString(),
                    color: Colors.green,
                    icon: Icons.check_circle,
                  ),
                  summaryBox(
                    title: '30 Gün Kalan',
                    value: expiringSoon.length.toString(),
                    color: Colors.orange,
                    icon: Icons.warning,
                  ),
                  summaryBox(
                    title: 'Biten',
                    value: expired.length.toString(),
                    color: Colors.red,
                    icon: Icons.cancel,
                  ),
                ],
              ),

              const SizedBox(height: 24),

              if (expiringSoon.isNotEmpty) ...[
                const Text(
                  'Sözleşmesi 30 Gün İçinde Bitecekler',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ...expiringSoon.map((b) => businessCard(context, b)),
                const SizedBox(height: 18),
              ],

              if (expired.isNotEmpty) ...[
                const Text(
                  'Sözleşmesi Bitenler',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ...expired.map((b) => businessCard(context, b)),
                const SizedBox(height: 18),
              ],

              const Text(
                'Tüm Sözleşmeler',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              if (businesses.isEmpty)
                const Text('Henüz işletme yok')
              else
                ...businesses.map((b) => businessCard(context, b)),
            ],
          );
        },
      ),
    );
  }
}