import 'package:flutter/material.dart';

import '../../models/customer.dart';
import '../../models/customer_product_counter.dart';
import '../../services/customer_product_counter_service.dart';

class CustomerProductCountersScreen extends StatelessWidget {
  final Customer customer;

  const CustomerProductCountersScreen({
    super.key,
    required this.customer,
  });

  double progressValue(CustomerProductCounter counter) {
    if (counter.targetCount <= 0) return 0;
    final value = counter.currentCount / counter.targetCount;
    return value > 1 ? 1 : value;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('Ürün Sayaçlarım'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<CustomerProductCounter>>(
        stream: CustomerProductCounterService.watchByCustomer(customer.id),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Ürün sayaçları yüklenemedi'),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final counters = snapshot.data!;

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
                    const Icon(Icons.local_bar, color: Colors.white, size: 42),
                    const SizedBox(height: 14),
                    const Text(
                      'Ürün Sayaçlarım',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      customer.fullName,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Örn: 20 Corona içince 1 Corona hediyesi burada takip edilir.',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              if (counters.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'Henüz ürün sayacınız yok.\nİşletmede ürün aldıkça sayaçlarınız burada görünecek.',
                      style: TextStyle(fontSize: 16, color: Colors.black54),
                    ),
                  ),
                )
              else
                ...counters.map(
                  (counter) {
                    final completed =
                        counter.currentCount >= counter.targetCount;
                    final remaining =
                        counter.targetCount - counter.currentCount;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 14),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: completed
                                      ? Colors.green
                                      : Colors.deepPurple,
                                  child: Icon(
                                    completed ? Icons.check : Icons.local_bar,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        counter.productName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        completed
                                            ? 'Ödül hakkı kazandınız'
                                            : '$remaining adet kaldı',
                                        style: TextStyle(
                                          color: completed
                                              ? Colors.green
                                              : Colors.black54,
                                          fontWeight: completed
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${counter.currentCount} / ${counter.targetCount}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20,
                                    color: completed
                                        ? Colors.green
                                        : Colors.black87,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            LinearProgressIndicator(
                              value: progressValue(counter),
                              minHeight: 10,
                              borderRadius: BorderRadius.circular(20),
                            ),

                            if (counter.isRedeemed) ...[
                              const SizedBox(height: 12),
                              const Text(
                                'Bu ödül kullanıldı',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ],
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
