import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/business.dart';
import '../../models/customer.dart';
import 'customer_change_password_screen.dart';

class CustomerProfileScreen extends StatelessWidget {
  final Business business;
  final Customer customer;

  const CustomerProfileScreen({
    super.key,
    required this.business,
    required this.customer,
  });

  Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();

    await FirebaseAuth.instance.signOut();
    await prefs.remove('customer_email');
    await prefs.remove('customer_business_id');

    if (!context.mounted) return;

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('Profilim'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.deepPurple,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.person, color: Colors.white, size: 42),
                const SizedBox(height: 14),
                Text(
                  customer.fullName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  business.name,
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          Card(
            child: ListTile(
              leading: const Icon(Icons.phone, color: Colors.deepPurple),
              title: const Text('Telefon'),
              subtitle: Text(customer.phone),
            ),
          ),

          Card(
            child: ListTile(
              leading: const Icon(Icons.email, color: Colors.deepPurple),
              title: const Text('E-posta'),
              subtitle: Text(customer.email),
            ),
          ),

          Card(
            child: ListTile(
              leading: const Icon(Icons.lock, color: Colors.deepPurple),
              title: const Text('Şifre Değiştir'),
              subtitle: const Text('Müşteri hesabı şifrenizi güncelleyin'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CustomerChangePasswordScreen(),
                  ),
                );
              },
            ),
          ),

          Card(
            child: ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Çıkış Yap'),
              subtitle: const Text('Bu cihazdaki kayıtlı girişi kapat'),
              onTap: () => logout(context),
            ),
          ),
        ],
      ),
    );
  }
}
