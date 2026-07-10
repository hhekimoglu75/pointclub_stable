import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../models/business.dart';
import '../../services/business_service.dart';
import '../customer/customer_join_screen.dart';
import 'create_business_screen.dart';
import 'business_list_screen.dart';
import 'backup_screen.dart';
import 'subscription_screen.dart';
import 'business_admins_screen.dart';
import 'cashbox_screen.dart';

class SuperAdminDashboardScreen extends StatelessWidget {
  const SuperAdminDashboardScreen({super.key});

  bool isContractExpired(Business business) {
    return business.contractEndDate.isBefore(DateTime.now()) ||
        business.contractStatus == 'expired';
  }

  bool isContractExpiringSoon(Business business) {
    final daysLeft = business.contractEndDate.difference(DateTime.now()).inDays;
    return daysLeft >= 0 &&
        daysLeft <= 30 &&
        business.contractStatus == 'active';
  }

  double totalContractAmount(List<Business> businesses) {
    double total = 0;

    for (final business in businesses) {
      total += business.contractAmount;
    }

    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('Ana Admin Paneli'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Çıkış',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => const CustomerJoinScreen(),
                ),
                (_) => false,
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<List<Business>>(
        stream: BusinessService.watchAllBusinesses(),
        builder: (context, snapshot) {
          final businesses = snapshot.data ?? [];

          final totalCount = businesses.length;
          final activeCount = businesses.where((b) => b.isActive).length;
          final expiringSoonCount = businesses
              .where(isContractExpiringSoon)
              .length;
          final expiredCount = businesses.where(isContractExpired).length;
          final totalAmount = totalContractAmount(businesses);

          return LayoutBuilder(
            builder: (context, constraints) {
              final contentWidth = constraints.maxWidth > 980
                  ? 980.0
                  : constraints.maxWidth;

              return Center(
                child: SizedBox(
                  width: contentWidth,
                  child: ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      const Text(
                        'PointClub Yönetim',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      Row(
                        children: [
                          Expanded(
                            child: SummaryBox(
                              title: 'İşletme',
                              value: totalCount.toString(),
                              icon: Icons.store,
                              color: Colors.deepPurple,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SummaryBox(
                              title: 'Aktif',
                              value: activeCount.toString(),
                              icon: Icons.check_circle,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: SummaryBox(
                              title: '30 Gün Kalan',
                              value: expiringSoonCount.toString(),
                              icon: Icons.warning,
                              color: Colors.orange,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SummaryBox(
                              title: 'Sözleşmesi Biten',
                              value: expiredCount.toString(),
                              icon: Icons.cancel,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const CircleAvatar(
                              backgroundColor: Colors.deepPurple,
                              child: Icon(Icons.payments, color: Colors.white),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Toplam Sözleşme Tutarı',
                                    style: TextStyle(color: Colors.black54),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    totalAmount.toStringAsFixed(2),
                                    style: const TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Text(
                                    'Farklı para birimleri ayrı raporda detaylandırılacak.',
                                    style: TextStyle(
                                      color: Colors.black45,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      AdminCard(
                        icon: Icons.add_business,
                        title: 'Yeni İşletme Oluştur',
                        subtitle:
                            'İşletme bilgileri, sözleşme tutarı ve tarihlerini tanımla.',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const CreateBusinessScreen(),
                            ),
                          );
                        },
                      ),

                      AdminCard(
                        icon: Icons.store,
                        title: 'İşletme Listesi',
                        subtitle:
                            'Sistemde kayıtlı tüm işletmeleri görüntüle ve düzenle.',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const BusinessListScreen(),
                            ),
                          );
                        },
                      ),

                      AdminCard(
                        icon: Icons.description,
                        title: 'Sözleşme Raporları',
                        subtitle:
                            'Biten, yaklaşan ve aktif sözleşmeleri takip et.',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SubscriptionScreen(),
                            ),
                          );
                        },
                      ),

                      AdminCard(
                        icon: Icons.verified_user,
                        title: 'İşletme Yetkilileri',
                        subtitle: 'İşletme admin hesaplarını görüntüle.',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const BusinessAdminsScreen(),
                            ),
                          );
                        },
                      ),

                      AdminCard(
                        icon: Icons.account_balance_wallet,
                        title: 'Kasa / Tahsilatlar',
                        subtitle:
                            'İşletmelerden alınan ödemeleri ve kasayı takip et.',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const CashboxScreen(),
                            ),
                          );
                        },
                      ),

                      AdminCard(
                        icon: Icons.backup,
                        title: 'Yedekleme',
                        subtitle: 'İşletme bazlı ve tam sistem yedeği oluştur.',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const BackupScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class SummaryBox extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const SummaryBox({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 30),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class AdminCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const AdminCard({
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
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
