# CafeApp — Cafe & Restoran Keşif ve İşletme Yönetim Uygulaması

Flutter ve Firebase kullanılarak geliştirilen; müşteriler için yakındaki kafe/restoranları keşfetme ve işletme sahipleri için menü, stok ve yönetim paneli sunan mobil uygulamadır.

> **Durum Notu:** Çekirdek kullanıcı/işletme akışları, koyu espresso temalı arayüz ve Firebase entegrasyonları geliştirilmiştir; aktif geliştirme/prototip niteliğindedir.

## Özellikler

- **Çift Rol Deneyimi (Müşteri & İşletme):** Giriş ve onboarding akışları (`entry_screen`, `user_auth_screen`, `user_onboarding_screen`, `business_setup_screen`).
- **Mekan Keşfi & Konum:** Türkiye coğrafi verileri ve harita/konum desteği ile kafe & restoran listeleme (`main_screen`, `turkey_geo_data`).
- **İşletme Yönetim Paneli (`business_dashboard_screen`):** Menü düzenleme (`menu_screen`), stok yönetimi (`stock_management_screen`) ve müşteri detay ekranları (`customer_detail_screen`).
- **Dark Espresso Premium UI:** Özel renk paleti, Google Fonts ve yeniden kullanılabilir arayüz bileşenleri (`premium_ui.dart`, `splash_screen.dart`).

## Teknoloji Yığını

- **Mobil Framework:** Flutter / Dart (Material 3)
- **Backend & Veritabanı:** Firebase Core, Firebase Auth, Cloud Firestore, Firebase Storage
- **UI:** Google Fonts, özel Dark Espresso tema

## Kurulum

> Güvenlik nedeniyle Firebase yapılandırma dosyaları ve Google Maps API anahtarı repoya dahil edilmemiştir.

1. Firebase projenizi bağlayın (`flutterfire configure` ile veya `lib/firebase_options.example.dart` dosyasını `lib/firebase_options.dart` olarak kopyalayıp doldurun).
2. `android/app/google-services.json` ve `ios/Runner/GoogleService-Info.plist` dosyalarınızı ekleyin.
3. `android/app/src/main/AndroidManifest.xml` içindeki `YOUR_GOOGLE_MAPS_API_KEY` alanına kendi Google Maps anahtarınızı girin.
4. Uygulamayı başlatın:

```bash
flutter pub get
flutter run
```
