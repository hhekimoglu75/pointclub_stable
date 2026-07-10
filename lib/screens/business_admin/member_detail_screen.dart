import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/business.dart';
import '../../models/customer.dart';
import '../../models/point_transaction.dart';
import '../../models/staff_user.dart';
import '../../services/customer_service.dart';
import '../../services/point_transaction_service.dart';

class MemberDetailScreen extends StatelessWidget {
  final Business business;
  final Customer customer;
  final StaffUser? currentStaff;

  const MemberDetailScreen({
    super.key,
    required this.business,
    required this.customer,
    this.currentStaff,
  });

  bool get canResetPassword {
    final staff = currentStaff;
    if (staff == null || staff.isOwner) return true;
    return staff.canResetCustomerPassword;
  }

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  String formatDateTime(DateTime date) {
    return '${formatDate(date)} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  String transactionText(PointTransaction t) {
    if (t.type == 'spend') return '-${t.earnedPoints.abs()} TL';
    return '+${t.earnedPoints.abs()} TL';
  }

  Color transactionColor(PointTransaction t) {
    if (t.type == 'spend') return Colors.red;
    if (t.type == 'birthday_bonus') return Colors.purple;
    if (t.type == 'campaign_bonus') return Colors.orange;
    return Colors.green;
  }

  Future<void> sendResetMail(BuildContext context, Customer customer) async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: customer.email.trim().toLowerCase(),
      );

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${customer.email} adresine şifre sıfırlama maili gönderildi',
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Şifre sıfırlama maili gönderilemedi: $e')),
      );
    }
  }

  String typeText(String type) {
    switch (type) {
      case 'birthday_bonus':
        return 'Doğum Günü Bonusu';
      case 'campaign_bonus':
        return 'Kampanya Bonusu';
      case 'spend':
        return 'TL Kullanımı';
      default:
        return 'TL Kazanımı';
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Customer?>(
      stream: CustomerService.watchCustomerById(customer.id),
      builder: (context, customerSnapshot) {
        final currentCustomer = customerSnapshot.data ?? customer;

        return Scaffold(
          backgroundColor: const Color(0xFFF8F5FF),
          appBar: AppBar(
            title: Text(currentCustomer.fullName),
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
                      currentCustomer.fullName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Toplam TL: ${currentCustomer.totalPoints} TL',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Üye Bilgileri',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text('Telefon: ${currentCustomer.phone}'),
                      Text('E-posta: ${currentCustomer.email}'),
                      Text(
                        'Doğum Tarihi: ${formatDate(currentCustomer.birthDate)}',
                      ),
                      Text(
                        'Kayıt Tarihi: ${formatDate(currentCustomer.createdAt)}',
                      ),
                      Text(
                        'Durum: ${currentCustomer.isActive ? "Aktif" : "Pasif"}',
                      ),
                    ],
                  ),
                ),
              ),
              if (canResetPassword) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () => sendResetMail(context, currentCustomer),
                    icon: const Icon(Icons.lock_reset),
                    label: const Text('Şifre Sıfırlama Maili Gönder'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              const Text(
                'Son TL Hareketleri',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              StreamBuilder<List<PointTransaction>>(
                stream: PointTransactionService.watchByCustomer(
                  currentCustomer.id,
                ),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(18),
                        child: Text('İşlem geçmişi yüklenemedi'),
                      ),
                    );
                  }

                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final transactions = snapshot.data!;

                  if (transactions.isEmpty) {
                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(18),
                        child: Text('Henüz işlem geçmişi yok'),
                      ),
                    );
                  }

                  return Column(
                    children: transactions.take(20).map((t) {
                      final color = transactionColor(t);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: color,
                            child: const Icon(
                              Icons.receipt,
                              color: Colors.white,
                            ),
                          ),
                          title: Text(typeText(t.type)),
                          subtitle: Text(
                            '${t.note.isEmpty ? "-" : t.note}\n'
                            '${formatDateTime(t.createdAt)}',
                          ),
                          trailing: Text(
                            transactionText(t),
                            style: TextStyle(
                              color: color,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
