import 'package:flutter/material.dart';

enum LegalDocumentType { privacy, terms }

class LegalDocumentScreen extends StatelessWidget {
  final LegalDocumentType type;

  const LegalDocumentScreen({super.key, required this.type});

  String get title {
    switch (type) {
      case LegalDocumentType.privacy:
        return 'Gizlilik Politikası';
      case LegalDocumentType.terms:
        return 'Kullanım Şartları';
    }
  }

  List<LegalSection> get sections {
    switch (type) {
      case LegalDocumentType.privacy:
        return const [
          LegalSection(
            title: 'Toplanan Bilgiler',
            body:
                'PointClub; üyelik oluşturmak, sadakat bakiyesi göstermek ve QR işlemlerini gerçekleştirmek için ad soyad, e-posta, telefon, doğum tarihi, işletme üyeliği, işlem geçmişi ve ödül kullanım bilgilerini işler.',
          ),
          LegalSection(
            title: 'Kullanım Amacı',
            body:
                'Bilgiler; müşteri hesabını yönetmek, TL/puan hareketlerini takip etmek, kampanya ve ödülleri uygulamak, güvenliği sağlamak ve yasal yükümlülükleri yerine getirmek amacıyla kullanılır.',
          ),
          LegalSection(
            title: 'QR ve Kamera Kullanımı',
            body:
                'Kamera yalnızca işletme veya müşteri QR kodlarını okutmak için kullanılır. Kamera görüntüleri uygulama tarafından kalıcı olarak kaydedilmez.',
          ),
          LegalSection(
            title: 'Veri Saklama ve Silme',
            body:
                'Müşteri, profil ekranından hesabını silebilir. Hesap silindiğinde müşteri kaydı ve oturum bilgileri kaldırılır. Yasal veya finansal kayıt zorunluluğu bulunan işlem kayıtları işletme mevzuatı kapsamında saklanabilir.',
          ),
          LegalSection(
            title: 'İletişim',
            body:
                'Gizlilik ve veri talepleri için işletme yetkilisi veya PointClub destek kanalı ile iletişime geçilebilir.',
          ),
        ];
      case LegalDocumentType.terms:
        return const [
          LegalSection(
            title: 'Hizmetin Kapsamı',
            body:
                'PointClub, işletmelerin müşterilerine sadakat bakiyesi, kampanya, ödül ve QR tabanlı işlem deneyimi sunmasını sağlayan bir platformdur.',
          ),
          LegalSection(
            title: 'Müşteri Sorumlulukları',
            body:
                'Müşteri, doğru üyelik bilgileri sağlamaktan, hesabını güvenli tutmaktan ve QR kartını yalnızca kendi işlemleri için kullanmaktan sorumludur.',
          ),
          LegalSection(
            title: 'İşletme Sorumlulukları',
            body:
                'Kampanya şartları, ödül stokları, bakiye kullanımı ve kasada yapılan işlemler ilgili işletmenin sorumluluğundadır.',
          ),
          LegalSection(
            title: 'Ödül ve Bakiye Kullanımı',
            body:
                'Bakiye ve ödüller ilgili işletmenin kurallarına göre kazanılır ve kullanılır. Kullanım koşulları kampanya veya ödül bazında değişebilir.',
          ),
          LegalSection(
            title: 'Hesap Kapatma',
            body:
                'Müşteri dilediği zaman profil ekranından hesabını silebilir. Silme sonrası aktif üyelik erişimi kapatılır.',
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: Text(title),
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
                Icon(
                  type == LegalDocumentType.privacy
                      ? Icons.privacy_tip
                      : Icons.description,
                  color: Colors.white,
                  size: 42,
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Son güncelleme: 10.07.2026',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          ...sections.map(
            (section) => Card(
              margin: const EdgeInsets.only(bottom: 14),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      section.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(section.body, style: const TextStyle(height: 1.4)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LegalSection {
  final String title;
  final String body;

  const LegalSection({required this.title, required this.body});
}
