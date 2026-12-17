# Bölüşelim

Her gün aynı yolu gidenlerin yol masrafını bölüştüğü Flutter uygulaması.

## Özellikler

- E-posta ve Google ile giriş, e-posta doğrulama (Firebase Auth)
- Yolculuk oluşturma ve haritadan konum seçme (flutter_map)
- Yolculuk arama, verdiğim ve katıldığım yolculukları listeleme
- Veriler Cloud Firestore'da, erişim `firestore.rules` ile korunur

## Proje yapısı

```
lib/
  main.dart          uygulama girişi
  screens/           giriş, doğrulama, arama, yolculuk oluşturma, listeler
  store.dart         Firestore işlemleri
  models.dart        veri modelleri
  map_picker.dart    haritadan konum seçme
firestore.rules      Firestore güvenlik kuralları
rules_test/          güvenlik kuralı testleri (Firebase emülatörü)
test/                Flutter widget testleri
```

## Çalıştırma

Gereksinimler: Flutter SDK, Node.js, Java 21 (Firebase emülatörü için).

`lib/firebase_options.dart` yerel emülatöre bağlanan yer tutucu değerler içerir.
Gerçek bir Firebase projesine bağlamak için `flutterfire configure` çalıştırın.

1. Emülatörü ayrı bir terminalde başlatın ve açık bırakın:

   ```powershell
   $env:JAVA_HOME = 'C:\Program Files\Java\jdk-21'
   $env:Path = "$env:JAVA_HOME\bin;$env:Path"
   cd rules_test
   npm install
   npx firebase --config ../firebase.json --project demo-boluselim emulators:start --only auth,firestore
   ```

2. Uygulamayı çalıştırın:

   ```powershell
   flutter pub get
   flutter run
   ```

## Testler

```powershell
flutter test
```

Güvenlik kuralı testleri (Java 21 gerekir, yukarıdaki iki `$env:` satırını bu terminalde de çalıştırın):

```powershell
cd rules_test
npm test
```

Çıktıdaki kırmızı `PERMISSION_DENIED` satırları hata değildir; reddedilmesi beklenen işlemlerin kayıtlarıdır.
