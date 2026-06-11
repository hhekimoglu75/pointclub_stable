import 'package:flutter/material.dart';

import '../../models/business.dart';
import '../../models/customer.dart';
import 'customer_campaigns_screen.dart';
import 'customer_point_transactions_screen.dart';

class CustomerHomeScreen extends StatelessWidget {
  final Business business;
  final Customer customer;

  const CustomerHomeScreen({
    super.key,
    required this.business,
    required this.customer,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(business.name),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Hoş Geldiniz',
            style: TextStyle(color: Colors.grey.shade700),
          ),
          const SizedBox(height: 8),

          Text(
            'Sn. ${customer.fullName}',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(26),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4B22C8), Color(0xFF7C4DFF)],
              ),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Toplam Puan',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 8),
                Text(
                  '${customer.totalPoints}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 46,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Puanlarınızı restoranda indirim veya ödül için kullanabilirsiniz.',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Card(
            child: ListTile(
              leading: const Icon(Icons.store, color: Colors.deepPurple),
              title: Text(business.name),
              subtitle: Text('${business.address} • Kod: ${business.code}'),
            ),
          ),



          Card(
            child: ListTile(
              leading: const Icon(Icons.stars, color: Colors.deepPurple),
              title: const Text('Puan Hareketlerim'),
              subtitle: const Text('Kazandığınız ve kullandığınız puanları görün'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CustomerPointTransactionsScreen(
                      customer: customer,
                    ),
                  ),
                );
              },
            ),
          ),

          Card(
            child: ListTile(
              leading: const Icon(Icons.campaign, color: Colors.deepPurple),
              title: const Text('Aktif Kampanyalar'),
              subtitle: const Text('İşletmenin kampanyalarını görüntüleyin'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CustomerCampaignsScreen(
                      business: business,
                    ),
                  ),
                );
              },
            ),
          ),

        ],
      ),
    );
  }
}
