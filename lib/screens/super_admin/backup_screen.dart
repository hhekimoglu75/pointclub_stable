import 'package:flutter/material.dart';
import '../../models/business.dart';
import '../../services/business_service.dart';
import '../../services/backup_service.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  String backupText = '';

  void createBusinessBackup(Business business) {
    setState(() {
      backupText = BackupService.createBusinessBackupJson(business);
    });
  }

  void createFullBackup(List<Business> businesses) {
    setState(() {
      backupText = BackupService.createFullSystemBackupJson(businesses);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('Yedekleme'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Business>>(
        stream: BusinessService.watchAllBusinesses(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Yedek verileri yüklenemedi'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final businesses = snapshot.data!;

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Text(
                'Tam Sistem Yedeği',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () => createFullBackup(businesses),
                  icon: const Icon(Icons.backup),
                  label: const Text('Tüm Sistemin Yedeğini Oluştur'),
                ),
              ),

              const SizedBox(height: 28),

              const Text(
                'İşletme Bazlı Yedek',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              if (businesses.isEmpty)
                const Text('Henüz işletme yok'),

              ...businesses.map(
                (business) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          business.isActive ? Colors.green : Colors.red,
                      child: const Icon(Icons.store, color: Colors.white),
                    ),
                    title: Text(
                      business.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('Kod: ${business.code}'),
                    trailing: ElevatedButton(
                      onPressed: () => createBusinessBackup(business),
                      child: const Text('Yedek Al'),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              const Text(
                'Oluşturulan Yedek',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: SelectableText(
                  backupText.isEmpty
                      ? 'Henüz yedek oluşturulmadı'
                      : backupText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontFamily: 'monospace',
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}