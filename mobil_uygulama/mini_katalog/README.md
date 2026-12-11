# Mini Katalog Uygulaması

Flutter Günlük Eğitim programı kapsamında geliştirilmiş, **yalnızca Flutter SDK'nın varsayılan `material.dart` kütüphanesini** kullanan temel seviye mobil ürün kataloğu uygulamasıdır. Harici bir üçüncü parti paket içermez.

- **GitHub Deposu**: https://github.com/ecarmu/software_persona_projects/tree/main/mobil_uygulama/mini_katalog

## Proje Özeti

Uygulama; eğitim haftası boyunca hedeflenen temel Flutter kazanımlarını tek bir bütünleşik projede bir araya getirir:

- **Ana Sayfa (`HomeScreen`)**: Banner görseli (`Image.asset`), yatay kategori kısayolları ve öne çıkan ürünler listesi (`ListView.separated`).
- **Ürün Listesi (`ProductListScreen`)**: `GridView.builder` ve `ListView.builder` (Card + ListTile) arasında geçiş, gerçek zamanlı arama (`TextField`) ve kategori bazlı filtreleme (`ChoiceChip`).
- **Ürün Detayı (`ProductDetailScreen`)**: `Hero` animasyonlu ürün görseli, teknik özellikler (`specs` Map), ürün açıklaması, adet seçici ve sepete ekleme (`SnackBar` geri bildirimi).
- **Sepet Simülasyonu (`CartScreen`)**: `ChangeNotifier` tabanlı state yönetimi ile ürün ekleme, adet artırma/azaltma, toplam tutar hesaplama ve demo sipariş onay diyaloğu.
- **Navigasyon ve Route Arguments**: `Navigator.pushNamed` ve `onGenerateRoute` ile sayfalar arası tip güvenli veri taşıma (`ProductListArgs`, `ProductDetailArgs`).
- **JSON Modelleme ve Asset Yönetimi**: `Product`, `CatalogMeta`, `CatalogResponse` sınıfları (`fromJson` / `toJson`) ve `assets/data/products.json` üzerinden `rootBundle` ile veri okuma.

## Kullanılan Flutter Sürümü ve Araçlar

- **Flutter SDK**: `3.50.3` (Dart SDK `3.14.3`)
- **Paketler**: Yalnızca `flutter` (`package:flutter/material.dart`, `package:flutter/services.dart`, `package:flutter/foundation.dart`)
- **IDE**: Visual Studio Code / Android Studio

> Yerel makinenizdeki sürümü kontrol etmek için `flutter --version` komutunu çalıştırabilirsiniz.

## Klasör Yapısı

```text
mini_katalog/
├── assets/
│   ├── data/
│   │   └── products.json          # wantapi.com/products.php eğitim verisi
│   └── images/
│       ├── banner.png             # Ana sayfa banner görseli
│       └── products/              # Ürün görselleri (PNG)
├── lib/
│   ├── data/
│   │   └── product_repository.dart # JSON okuma ve arama/filtreleme mantığı
│   ├── models/
│   │   └── product.dart           # Product, CatalogMeta, CatalogResponse
│   ├── routes/
│   │   └── app_routes.dart        # Named route sabitleri ve Route Arguments
│   ├── screens/
│   │   ├── cart_screen.dart       # Sepet simülasyonu ekranı
│   │   ├── home_screen.dart       # Ana sayfa
│   │   ├── product_detail_screen.dart # Ürün detay sayfası
│   │   └── product_list_screen.dart   # GridView / ListView katalog ekranı
│   ├── state/
│   │   └── cart_controller.dart   # ChangeNotifier tabanlı sepet durumu
│   ├── theme/
│   │   └── app_theme.dart         # Material 3 tema ve renk paleti
│   ├── widgets/
│   │   ├── cart_icon_button.dart  # Rozetli sepet ikonu
│   │   ├── product_card.dart      # GridView ürün kartı
│   │   ├── product_image.dart     # Asset + fallback görsel widget'ı
│   │   └── product_list_tile.dart # Card + ListTile ürün satırı
│   └── main.dart                  # Uygulama giriş noktası ve router
├── screenshots/                   # Teslim ekran görüntüleri için klasör
├── test/
│   └── widget_test.dart           # Model, sepet ve navigasyon testleri
└── pubspec.yaml
```

## Veri Kaynakları (Eğitim Amaçlı)

Proje içindeki demo veriler ve görseller aşağıdaki eğitim kaynaklarından alınarak yerel asset olarak projeye dahil edilmiştir:

- Banner görseli: `https://wantapi.com/assets/banner.png` -> `assets/images/banner.png`
- Ürün verileri: `https://wantapi.com/products.php` -> `assets/data/products.json`

## Çalıştırma Adımları

1. Proje dizinine geçin:
   ```bash
   cd mini_katalog
   ```
2. Bağımlılıkları doğrulayın:
   ```bash
   flutter pub get
   ```
3. Statik analiz ve testleri çalıştırın:
   ```bash
   flutter analyze
   flutter test
   ```
4. Android Emulator, fiziksel cihaz veya Chrome üzerinde uygulamayı başlatın:
   ```bash
   flutter run
   ```

## Ekran Görüntüleri

| Ana Sayfa | Ürün Listesi (GridView) | Ürün Detayı | Sepet |
| :---: | :---: | :---: | :---: |
| ![Ana Sayfa](screenshots/home.png) | ![Ürün Listesi](screenshots/list.png) | ![Ürün Detayı](screenshots/detail.png) | ![Sepet](screenshots/cart.png) |
