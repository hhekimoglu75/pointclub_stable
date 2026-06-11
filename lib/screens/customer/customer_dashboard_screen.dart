import 'package:flutter/material.dart';

import '../../models/customer.dart';
import 'customer_rewards_screen.dart';

class CustomerDashboardScreen extends StatelessWidget {
  final Customer customer;

  const CustomerDashboardScreen({
    super.key,
    required this.customer,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('Müşteri Paneli'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.deepPurple,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 48,
                ),
                const SizedBox(height: 16),
                Text(
                  customer.fullName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  customer.phone,
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 18),
                Text(
                  '${customer.totalPoints} Puan',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          CustomerMenuCard(
            icon: Icons.card_giftcard,
            title: 'Ödüllerim',
            subtitle: 'Kazandığınız ürün, indirim ve kuponları görün.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CustomerRewardsScreen(
                    customer: customer,
                  ),
                ),
              );
            },
          ),

          const CustomerMenuCard(
            icon: Icons.qr_code_2,
            title: 'QR Kartım',
            subtitle: 'Kasada göstereceğiniz müşteri QR kartı.',
          ),

          const CustomerMenuCard(
            icon: Icons.stars,
            title: 'Puanlarım',
            subtitle: 'İşletmelere göre puan durumunuzu görün.',
          ),

          const CustomerMenuCard(
            icon: Icons.local_bar,
            title: 'Ürün Sayaçlarım',
            subtitle: 'Corona 12/20, kahve 4/10 gibi ilerlemeleri görün.',
          ),

          const CustomerMenuCard(
            icon: Icons.campaign,
            title: 'Kampanyalar',
            subtitle: 'Üye olduğunuz işletmelerin aktif kampanyaları.',
          ),
        ],
      ),
    );
  }
}

class CustomerMenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const CustomerMenuCard({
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