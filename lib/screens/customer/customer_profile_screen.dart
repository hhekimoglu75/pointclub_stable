import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/business.dart';
import '../../models/customer.dart';
import '../../services/customer_service.dart';
import '../customer/customer_join_screen.dart';
import '../legal/legal_document_screen.dart';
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

    Navigator.of(context).popUntil((route) => route.isFirst);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const CustomerJoinScreen()),
    );
  }

  Future<void> deleteAccount(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hesabınızı silmek istiyor musunuz?'),
        content: const Text(
          'Bu işlem müşteri üyeliğinizi ve bu cihazdaki oturumunuzu kaldırır. İşlem geri alınamaz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Hesabımı Sil',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final authUser = FirebaseAuth.instance.currentUser;

      await CustomerService.deleteCustomer(customer.id);

      if (authUser != null) {
        await authUser.delete();
      }

      await prefs.remove('customer_email');
      await prefs.remove('customer_business_id');

      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Hesabınız silindi')));

      Navigator.popUntil(context, (route) => route.isFirst);
    } on FirebaseAuthException catch (e) {
      if (!context.mounted) return;

      final message = e.code == 'requires-recent-login'
          ? 'Güvenlik için tekrar giriş yapıp hesap silme işlemini yeniden deneyin.'
          : 'Hesap silinemedi: ${e.message ?? e.code}';

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Hesap silinemedi: $e')));
    }
  }

  void openLegalDocument(BuildContext context, LegalDocumentType type) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LegalDocumentScreen(type: type)),
    );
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
              leading: const Icon(Icons.privacy_tip, color: Colors.deepPurple),
              title: const Text('Gizlilik Politikası'),
              subtitle: const Text('Verilerinizin nasıl işlendiğini görün'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () =>
                  openLegalDocument(context, LegalDocumentType.privacy),
            ),
          ),

          Card(
            child: ListTile(
              leading: const Icon(Icons.description, color: Colors.deepPurple),
              title: const Text('Kullanım Şartları'),
              subtitle: const Text('PointClub kullanım koşullarını okuyun'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => openLegalDocument(context, LegalDocumentType.terms),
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

          Card(
            child: ListTile(
              leading: const Icon(Icons.delete_forever, color: Colors.red),
              title: const Text('Hesabımı Sil'),
              subtitle: const Text('Müşteri hesabınızı kalıcı olarak kapatın'),
              onTap: () => deleteAccount(context),
            ),
          ),
        ],
      ),
    );
  }
}
