import 'package:flutter/material.dart';
import 'premium_ui.dart';
import 'main.dart';

class LegalDocumentScreen extends StatelessWidget {
  final String title;
  final String content;

  const LegalDocumentScreen({super.key, required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDark,
      appBar: AppBar(
        backgroundColor: kDark,
        foregroundColor: kCream,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        centerTitle: true,
        elevation: 0,
      ),
      body: PremiumBackground(
        scrollable: true,
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
        child: GlassCard(
          padding: const EdgeInsets.all(24),
          child: Text(
            content,
            style: TextStyle(
              color: kCream.withOpacity(0.85),
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.6,
            ),
          ),
        ),
      ),
    );
  }
}

// PROFESYONEL HUKUKİ METİNLER (İleride avukatlarınızla güncelleyebilirsiniz)
class LegalTexts {
  static const String aboutUs = '''Cafe & Restaurant Finder, canlı stok takip sistemiyle mekan arayışını kökten değiştiren yenilikçi bir platformdur. 

Amacımız, kullanıcıları aradıkları lezzetlerle en hızlı ve doğru şekilde buluştururken, işletmelerin dijital vitrinlerini saniyeler içinde yönetmesini sağlamaktır. Yenilikçi harita algoritmamız ve canlı menü entegrasyonumuz sayesinde kapı kapı dolaşma devrini bitiriyoruz.

Geleceğin yeme-içme teknolojilerini bugünden inşa eden ekibimiz, kullanıcı deneyimini ve veri güvenliğini her zaman en ön planda tutmaktadır. Bizi tercih ettiğiniz için teşekkür ederiz.''';

  static const String termsOfService = '''KULLANICI SÖZLEŞMESİ VE KULLANIM ŞARTLARI

1. KABUL BEYANI
Bu uygulamayı indirerek, kurarak veya kullanarak bu sözleşmede yer alan tüm şartları okuduğunuzu, anladığınızı ve yasal olarak bağlayıcı olduğunu kabul etmiş olursunuz.

2. HİZMETİN KULLANIMI
Kullanıcı, uygulama içindeki canlı stok verilerinin işletmeler tarafından anlık olarak güncellendiğini; anlık gecikmelerden (internet kopması vb.) kaynaklı stok uyuşmazlıklarında platformumuzun doğrudan yasal sorumluluğu olmadığını kabul eder.

3. HESAP GÜVENLİĞİ
Kullanıcılar ve İşletmeler hesap bilgilerinin (E-posta, şifre ve işletme anahtarları) gizliliğinden tamamen kendileri sorumludur. 

4. FİKRİ MÜLKİYET
Uygulama içerisindeki vektörel ikonlar, premium tasarımlar, arayüzler ve marka algoritmaları Cafe & Restaurant Finder projesine aittir, kopyalanamaz ve çoğaltılamaz.''';

  static const String privacyPolicy = '''GİZLİLİK POLİTİKASI VE KİŞİSEL VERİLERİN KORUNMASI

Veri güvenliğiniz bizim için en büyük önceliktir. Sistemimiz aşağıdaki prensiplerle çalışır:

1. TOPLANAN VERİLER
Kayıt esnasında alınan Ad, Soyad, Yaş ve E-posta bilgileriniz ile uygulama kullanılırken arka planda anonimleştirilerek alınan anlık konum (GPS) verileriniz güvenli sunucularımızda saklanır.

2. VERİLERİN KULLANIM AMACI
Konum bilgileriniz, sadece size yakındaki mekanları ve mesafe hesaplamalarını sunabilmek amacıyla anlık olarak kullanılır. Geçmiş konum verileriniz depolanmaz veya üçüncü şahıs reklam şirketlerine satılmaz.

3. İŞLETME VERİLERİ
İşletmelere ait menü ve stok verileri şeffaf bir şekilde tüm kullanıcılara açıktır.

Hesabınızı silmek veya verilerinizin dökümünü talep etmek için uygulama destek kanallarıyla iletişime geçebilirsiniz.''';
}