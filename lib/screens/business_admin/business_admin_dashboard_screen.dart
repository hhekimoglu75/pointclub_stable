import 'package:flutter/material.dart';
import '../../models/business.dart';
import '../../models/staff_user.dart';
import '../staff_admin_entry_screen.dart';

import 'qr_transaction_screen.dart';
import 'members_screen.dart';
import 'business_qr_screen.dart';
import 'point_transactions_screen.dart';
import 'staff_management_screen.dart';
import 'point_rules_screen.dart';
import 'campaigns_screen.dart';
import 'campaign_products_screen.dart';
import 'reward_catalog_screen.dart';
import 'product_counter_screen.dart';
import 'customer_product_counters_screen.dart';
import 'balance_spend_screen.dart';
import 'reward_redemption_screen.dart';

class BusinessAdminDashboardScreen extends StatelessWidget {
  final Business business;
  final StaffUser? currentStaff;

  const BusinessAdminDashboardScreen({
    super.key,
    required this.business,
    this.currentStaff,
  });

  bool canAccess(bool Function(StaffUser staff) check) {
    final staff = currentStaff;
    if (staff == null || staff.isOwner) return true;
    return check(staff);
  }

  int menuCrossAxisCount(double width) {
    if (width >= 1100) return 6;
    if (width >= 900) return 5;
    if (width >= 700) return 4;
    if (width >= 430) return 3;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    final daysLeft = business.contractEndDate.difference(DateTime.now()).inDays;

    final menuItems = [
      DashboardMenuItem(
        icon: Icons.qr_code_2,
        title: 'İşletme QR',
        isVisible: canAccess((staff) => staff.canScanQr),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BusinessQrScreen(business: business),
          ),
        ),
      ),
      DashboardMenuItem(
        icon: Icons.qr_code_scanner,
        title: 'QR Okut',
        isVisible: canAccess((staff) => staff.canScanQr || staff.canAddSale),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => QrTransactionScreen(business: business),
          ),
        ),
      ),
      DashboardMenuItem(
        icon: Icons.group,
        title: 'Müşteriler',
        isVisible: canAccess((staff) => staff.canSeeMembers),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MembersScreen(
              business: business,
              currentStaff: currentStaff,
            ),
          ),
        ),
      ),
      DashboardMenuItem(
        icon: Icons.receipt_long,
        title: 'Hareketler',
        isVisible: canAccess((staff) => staff.canSeeReports),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PointTransactionsScreen(business: business),
          ),
        ),
      ),
      DashboardMenuItem(
        icon: Icons.payments,
        title: 'TL Kullan',
        isVisible: canAccess((staff) => staff.canRemoveBalance),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BalanceSpendScreen(business: business),
          ),
        ),
      ),
      DashboardMenuItem(
        icon: Icons.card_giftcard,
        title: 'Ödül Kullan',
        isVisible: canAccess(
          (staff) => staff.canAddSale || staff.canRemoveBalance,
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RewardRedemptionScreen(business: business),
          ),
        ),
      ),
      DashboardMenuItem(
        icon: Icons.manage_accounts,
        title: 'Personel',
        isVisible: canAccess((staff) => staff.canManageStaff),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => StaffManagementScreen(business: business),
          ),
        ),
      ),
      DashboardMenuItem(
        icon: Icons.settings,
        title: 'Kazanım Kuralları',
        isVisible: canAccess((staff) => staff.canEditPointRules),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PointRulesScreen(business: business),
          ),
        ),
      ),
      DashboardMenuItem(
        icon: Icons.campaign,
        title: 'Kampanyalar',
        isVisible: canAccess((staff) => staff.canCreateCampaign),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CampaignsScreen(business: business),
          ),
        ),
      ),
      DashboardMenuItem(
        icon: Icons.local_offer,
        title: 'Ürünler',
        isVisible: canAccess((staff) => staff.canCreateCampaign),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CampaignProductsScreen(business: business),
          ),
        ),
      ),
      DashboardMenuItem(
        icon: Icons.redeem,
        title: 'Ödül Kataloğu',
        isVisible: canAccess((staff) => staff.canCreateCampaign),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RewardCatalogScreen(business: business),
          ),
        ),
      ),
      DashboardMenuItem(
        icon: Icons.add_shopping_cart,
        title: 'Sayaç Ekle',
        isVisible: canAccess((staff) => staff.canAddSale),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductCounterScreen(business: business),
          ),
        ),
      ),
      DashboardMenuItem(
        icon: Icons.insights,
        title: 'Sayaç Takibi',
        isVisible: canAccess((staff) => staff.canSeeReports),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CustomerProductCountersScreen(business: business),
          ),
        ),
      ),
    ].where((item) => item.isVisible).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: Text('${business.name} Paneli'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Çıkış',
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => const StaffAdminEntryScreen(),
                ),
                (_) => false,
              );
            },
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final contentWidth = constraints.maxWidth > 1180
              ? 1180.0
              : constraints.maxWidth;

          return Center(
            child: SizedBox(
              width: contentWidth,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  BusinessPanelHeader(business: business),
                  const SizedBox(height: 18),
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
                          value: business.contractAmount <= 0
                              ? 'Ücretsiz'
                              : daysLeft < 0
                              ? 'Bitti'
                              : '$daysLeft Gün',
                          icon: Icons.description,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Menü',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: menuItems.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: menuCrossAxisCount(contentWidth),
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: contentWidth >= 700 ? 1.05 : 0.95,
                    ),
                    itemBuilder: (context, index) {
                      return DashboardIconButton(item: menuItems[index]);
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class BusinessPanelHeader extends StatelessWidget {
  final Business business;

  const BusinessPanelHeader({super.key, required this.business});

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final daysLeft = business.contractEndDate.difference(DateTime.now()).inDays;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4B22C8), Color(0xFF7C4DFF)],
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.store, color: Colors.white, size: 42),
          const SizedBox(height: 14),
          Text(
            business.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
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
            business.contractAmount <= 0
                ? 'Sözleşme: Tanımlanmadı / Ücretsiz'
                : 'Sözleşme: ${formatDate(business.contractEndDate)}',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 6),
          Text(
            business.contractAmount <= 0
                ? 'Ücretsiz kullanım'
                : daysLeft < 0
                ? 'Süresi doldu'
                : '$daysLeft gün kaldı',
            style: const TextStyle(
              color: Colors.white,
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.deepPurple, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
          ),
          Text(title, style: const TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }
}

class DashboardMenuItem {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isVisible;

  const DashboardMenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isVisible = true,
  });
}

class DashboardIconButton extends StatelessWidget {
  final DashboardMenuItem item;

  const DashboardIconButton({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 14,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 54,
              width: 54,
              decoration: BoxDecoration(
                color: Colors.deepPurple,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(item.icon, color: Colors.white, size: 30),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                item.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
