import 'package:flutter/material.dart';

import '../../models/customer.dart';
import '../../models/point_transaction.dart';
import '../../services/point_transaction_service.dart';

class CustomerPointTransactionsScreen extends StatelessWidget {
  final Customer customer;

  const CustomerPointTransactionsScreen({
    super.key,
    required this.customer,
  });

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  String typeText(String type) {
    switch (type) {
      case 'spend':
        return 'Puan Kullanımı';
      case 'bonus':
        return 'Bonus Puan';
      default:
        return 'Puan Kazanımı';
    }
  }

  IconData typeIcon(String type) {
    switch (type) {
      case 'spend':
        return Icons.remove_circle;
      case 'bonus':
        return Icons.stars;
      default:
        return Icons.add_circle;
    }
  }

  Color typeColor(String type) {
    switch (type) {
      case 'spend':
        return Colors.red;
      case 'bonus':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  String pointText(PointTransaction transaction) {
    if (transaction.type == 'spend') {
      return '-${transaction.earnedPoints.abs()}';
    }

    return '+${transaction.earnedPoints.abs()}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('Puan Hareketlerim'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<PointTransaction>>(
        stream: PointTransactionService.watchByCustomer(customer.id),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Puan hareketleri yüklenemedi'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final transactions = snapshot.data!;

          return ListView(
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
                    const Icon(Icons.stars, color: Colors.white, size: 42),
                    const SizedBox(height: 14),
                    const Text(
                      'Puan Hareketlerim',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Toplam Puan: ${customer.totalPoints}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              if (transactions.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'Henüz puan hareketiniz yok.',
                      style: TextStyle(fontSize: 16, color: Colors.black54),
                    ),
                  ),
                )
              else
                ...transactions.map(
                  (transaction) {
                    final color = typeColor(transaction.type);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 14),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(18),
                        leading: CircleAvatar(
                          backgroundColor: color,
                          child: Icon(
                            typeIcon(transaction.type),
                            color: Colors.white,
                          ),
                        ),
                        title: Text(
                          typeText(transaction.type),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${transaction.businessName}\n'
                          '${transaction.note.isEmpty ? "-" : transaction.note}\n'
                          '${formatDate(transaction.createdAt)}',
                        ),
                        trailing: Text(
                          pointText(transaction),
                          style: TextStyle(
                            color: color,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}
