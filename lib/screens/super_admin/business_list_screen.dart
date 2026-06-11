import 'package:flutter/material.dart';
import '../../models/business.dart';
import '../../services/business_service.dart';
import 'business_detail_screen.dart';

class BusinessListScreen extends StatefulWidget {
  const BusinessListScreen({super.key});

  @override
  State<BusinessListScreen> createState() => _BusinessListScreenState();
}

class _BusinessListScreenState extends State<BusinessListScreen> {
  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  String contractStatusText(String status) {
    switch (status) {
      case 'active':
        return 'Aktif Sözleşme';
      case 'expired':
        return 'Süresi Doldu';
      case 'cancelled':
        return 'İptal';
      default:
        return status;
    }
  }

  Color contractStatusColor(Business business) {
    final now = DateTime.now();

    if (business.contractStatus == 'cancelled') return Colors.red;
    if (business.contractEndDate.isBefore(now)) return Colors.red;
    if (business.contractEndDate.difference(now).inDays <= 30) {
      return Colors.orange;
    }

    return Colors.green;
  }

  String contractWarningText(Business business) {
    final now = DateTime.now();
    final daysLeft = business.contractEndDate.difference(now).inDays;

    if (business.contractStatus == 'cancelled') return 'İptal';
    if (daysLeft < 0) return 'Sözleşme Bitti';
    if (daysLeft <= 30) return '$daysLeft gün kaldı';

    return 'Bitiş: ${formatDate(business.contractEndDate)}';
  }

  Future<void> confirmDelete(Business business) async {
    final firstConfirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Silmek istediğinize emin misiniz?'),
        content: Text('${business.name} işletmesi silinecek.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hayır'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Evet'),
          ),
        ],
      ),
    );

    if (firstConfirm != true) return;

    final secondConfirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Son kez emin misiniz?'),
        content: const Text('Bu işlem geri alınamaz.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Evet, Sil',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (secondConfirm != true) return;

    await BusinessService.deleteBusiness(business.id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${business.name} silindi')),
    );
  }

  Widget sectionTitle(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Text(
        title,
        style: TextStyle(
          color: color,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget infoChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      margin: const EdgeInsets.only(right: 8, top: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget businessCard(Business business) {
    final contractColor = contractStatusColor(business);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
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
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: business.isActive ? Colors.green : Colors.red,
                child: const Icon(Icons.store, color: Colors.white),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      business.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('Kod: ${business.code}'),
                    Text('Yetkili: ${business.ownerName}'),
                    Text('Admin: ${business.adminEmail}'),
                    Text('Şifre: ${business.adminPassword}'),
                    const SizedBox(height: 8),
                    Wrap(
                      children: [
                        infoChip(
                          business.isActive ? 'Aktif' : 'Pasif',
                          business.isActive ? Colors.green : Colors.red,
                        ),
                        infoChip(
                          '${business.contractAmount.toStringAsFixed(2)} ${business.contractCurrency}',
                          Colors.deepPurple,
                        ),
                        infoChip(
                          contractStatusText(business.contractStatus),
                          contractColor,
                        ),
                        infoChip(
                          contractWarningText(business),
                          contractColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => confirmDelete(business),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('İşletme Listesi'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Business>>(
        stream: BusinessService.watchAllBusinesses(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('İşletmeler yüklenirken hata oluştu'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final businesses = snapshot.data!;
          final activeBusinesses =
              businesses.where((business) => business.isActive).toList();
          final passiveBusinesses =
              businesses.where((business) => !business.isActive).toList();

          if (businesses.isEmpty) {
            return const Center(
              child: Text(
                'Henüz işletme yok',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (activeBusinesses.isNotEmpty)
                sectionTitle('Aktif İşletmeler', Colors.green),
              ...activeBusinesses.map(businessCard),
              if (passiveBusinesses.isNotEmpty)
                sectionTitle('Pasif İşletmeler', Colors.red),
              ...passiveBusinesses.map(businessCard),
            ],
          );
        },
      ),
    );
  }
}