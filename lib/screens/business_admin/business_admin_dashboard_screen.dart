import 'package:flutter/material.dart';
import '../../models/business.dart';

import 'qr_transaction_screen.dart';
import 'members_screen.dart';
import 'business_qr_screen.dart';
import 'point_rules_screen.dart';
import 'point_transactions_screen.dart';
import 'campaign_products_screen.dart';
import 'product_counter_screen.dart';
import 'customer_product_counters_screen.dart';
import 'reward_catalog_screen.dart';
import 'campaigns_screen.dart';

class BusinessAdminDashboardScreen extends StatelessWidget {
  final Business business;

  const BusinessAdminDashboardScreen({
    super.key,
    required this.business,
  });

  @override
  Widget build(BuildContext context) {
    final daysLeft = business.contractEndDate.difference(DateTime.now()).inDays;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: Text('${business.name} Paneli'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          BusinessPanelHeader(business: business),

          const SizedBox(height: 22),

          Row(
            children: [
              Expanded(
                child: DashboardMiniBox(
                  title: 'Puan Sistemi',
                  value: 'Aktif',
                  icon: Icons.stars,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DashboardMiniBox(
                  title: 'Sözleşme',
                  value: daysLeft < 0 ? 'Bitti' : '$daysLeft Gün',
                  icon: Icons.description,
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          PanelActionCard(
            icon: Icons.qr_code_2,
            title: 'İşletme QR Kodu',
            subtitle: 'Müşterilerin işletmeye üye olması için QR oluştur.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BusinessQrScreen(
                    business: business,
                  ),
                ),
              );
            },
          ),

          PanelActionCard(
            icon: Icons.qr_code_scanner,
            title: 'Müşteri QR Okut / Puan Gir',
            subtitle: 'Müşteriyi seç, hesap tutarını gir, puanı otomatik ekle.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => QrTransactionScreen(
                    business: business,
                  ),
                ),
              );
            },
          ),

          PanelActionCard(
            icon: Icons.local_bar,
            title: 'Ürün Sayacı',
            subtitle: 'Müşterinin Corona, kahve, tatlı gibi ürün sayaçlarını güncelle.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProductCounterScreen(
                    business: business,
                  ),
                ),
              );
            },
          ),

          PanelActionCard(
            icon: Icons.bar_chart,
            title: 'Müşteri Ürün Sayaçları',
            subtitle: 'Corona 7/20, Kahve 3/10 gibi müşteri ürün ilerlemelerini gör.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CustomerProductCountersScreen(
                    business: business,
                  ),
                ),
              );
            },
          ),

          PanelActionCard(
            icon: Icons.receipt_long,
            title: 'Puan Hareketleri',
            subtitle: 'Hangi müşteriye hangi hesaptan kaç puan verildiğini gör.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PointTransactionsScreen(
                    business: business,
                  ),
                ),
              );
            },
          ),

          PanelActionCard(
            icon: Icons.group,
            title: 'Müşteriler',
            subtitle: '${business.name} üyelerini ve puanlarını görüntüle.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MembersScreen(
                    business: business,
                  ),
                ),
              );
            },
          ),

          PanelActionCard(
            icon: Icons.settings,
            title: 'Puanlama Ayarları',
            subtitle: 'Hesap tutarına göre puan basamakları oluştur.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PointRulesScreen(
                    business: business,
                  ),
                ),
              );
            },
          ),

          PanelActionCard(
            icon: Icons.local_offer,
            title: 'Kampanyalı Ürünler',
            subtitle: 'Corona, kahve, tatlı gibi kampanya yapılacak ürünleri tanımla.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CampaignProductsScreen(
                    business: business,
                  ),
                ),
              );
            },
          ),

          PanelActionCard(
            icon: Icons.redeem,
            title: 'Ödül Kataloğu',
            subtitle: 'Kahve, tatlı, indirim ve kupon gibi ödülleri tanımla.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RewardCatalogScreen(
                    business: business,
                  ),
                ),
              );
            },
          ),

          PanelActionCard(
            icon: Icons.card_giftcard,
            title: 'Kampanyalar',
            subtitle: 'Harcama, ziyaret, puan ve hediye kampanyaları oluştur.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CampaignsScreen(
                    business: business,
                  ),
                ),
              );
            },
          ),

          const PanelActionCard(
            icon: Icons.message,
            title: 'Müşteriye Mesaj Gönder',
            subtitle: 'Üyelere kampanya veya duyuru mesajı gönder.',
          ),

          const PanelActionCard(
            icon: Icons.manage_accounts,
            title: 'Personel Yönetimi',
            subtitle: 'Kasiyer, müdür ve personel yetkilerini yönet.',
          ),

          const PanelActionCard(
            icon: Icons.analytics,
            title: 'Raporlar',
            subtitle: 'Günlük, haftalık ve aylık işlem raporları.',
          ),
        ],
      ),
    );
  }
}

class BusinessPanelHeader extends StatelessWidget {
  final Business business;

  const BusinessPanelHeader({
    super.key,
    required this.business,
  });

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final daysLeft = business.contractEndDate.difference(DateTime.now()).inDays;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4B22C8), Color(0xFF7C4DFF)],
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.store, color: Colors.white, size: 46),
          const SizedBox(height: 16),

          Text(
            business.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'İşletme Kodu: ${business.code}',
            style: const TextStyle(color: Colors.white70),
          ),

          const SizedBox(height: 6),

          Text(
            'Sözleşme Bitiş: ${formatDate(business.contractEndDate)}',
            style: const TextStyle(color: Colors.white70),
          ),

          const SizedBox(height: 6),

          Text(
            daysLeft < 0
                ? 'Sözleşme Durumu: Süresi Doldu'
                : 'Sözleşme Durumu: $daysLeft gün kaldı',
            style: TextStyle(
              color: daysLeft < 0 ? Colors.redAccent.shade100 : Colors.white70,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class DashboardMiniBox extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const DashboardMiniBox({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.deepPurple, size: 30),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          Text(
            title,
            style: const TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

class PanelActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const PanelActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(18),
        leading: CircleAvatar(
          backgroundColor: Colors.deepPurple,
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}