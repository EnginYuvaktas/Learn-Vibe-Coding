# Kurulum rehberi

Bu rehberle Kampüs Panosu'nun hazır kodunu kendi bilgisayarında çalıştırır, kendi veritabanına bağlar, telefonuna kurar ve istersen kendi adresinde yayınlarsın. Adımları sırayla yap; her adımın sonunda ne görmen gerektiği yazıyor.

Herkes **kendi Firebase projesini** açar. Dersteki veritabanına bağlanmazsın, onun ayarları bu repoda yok.

> Uygulamayı Claude Code ile baştan kendin yapmak istiyorsan ya da terminali ilk kez açacaksan [Sıfırdan Kampüs Panosu](SIFIRDAN.md) belgesinden başla.

- [Neye ihtiyacın var?](#neye-ihtiyacın-var)
- [1. Programları kur](#1-programları-kur)
- [2. Kodu indir](#2-kodu-indir)
- [3. Firebase projeni aç](#3-firebase-projeni-aç)
- [4. Web uygulamasını çalıştır](#4-web-uygulamasını-çalıştır)
- [5. Mobil uygulamayı çalıştır](#5-mobil-uygulamayı-çalıştır)
- [6. Android telefona kur](#6-android-telefona-kur)
- [7. iPhone'da kullan](#7-iphoneda-kullan)
- [8. Kendi kopyanı yayınla](#8-kendi-kopyanı-yayınla)
- [9. Panonu yönet](#9-panonu-yönet)
- [10. Sık görülen hatalar](#10-sık-görülen-hatalar)
- [11. Sırada ne var?](#11-sırada-ne-var)

## Neye ihtiyacın var?

| Ne yapmak istiyorsun? | Bilgisayar | Hesap | Ücretli mi? |
| --- | --- | --- | --- |
| Web uygulamasını çalıştırmak ve yayınlamak | Windows, Mac ya da Linux | Google | Hayır |
| Mobil uygulamayı tarayıcıda ya da Android'de çalıştırmak | Windows, Mac ya da Linux | Google | Hayır |
| Yapay zekâ özelliklerini (fotoğraf, fiyat tahmini) kullanmak | Hangisi olursa | Google, Blaze planı | **Evet**, kart ister |
| Web sayfasını iPhone'un ana ekranına eklemek | Hangisi olursa | Google | Hayır |
| Mobil uygulamayı kendi iPhone'una kurmak | **Yalnızca Mac** | Google ve Apple | Hayır, ama 7 günde bir yeniden kurulur |
| Uygulamayı TestFlight ya da App Store ile dağıtmak | Mac | Apple Developer Program | **Evet**, yıllık üyelik |

Firebase'in ücretsiz planı (Spark) kart bilgisi istemez. Günlük kota 28 Aralık 2026'da Firestore için 50.000 okuma ve 20.000 yazmaydı. Kota dolarsa hizmet bir süre durur, sana fatura çıkmaz. Google girişi de bu planda çalışır. Yapay zekâ özellikleri, derste yazıldığı hâliyle kart isteyen Blaze planını gerektirir. Kart istemeyen seçeneği [Sıfırdan belgesi](SIFIRDAN.md#10-yapay-zekâ-özellikleri) anlatıyor.

## 1. Programları kur

**Web için bu ikisi yeter:**

1. [Git](https://git-scm.com/downloads).
2. [Node.js](https://nodejs.org), LTS sürümü. **24.12 ya da daha yeni** olmalı.

**Mobil için bunları da kur:**

3. [Visual Studio Code](https://code.visualstudio.com) ve içinden Flutter eklentisi. Eklenti Flutter'ı senin için indirir: Komut Paleti'ni aç (Windows'ta `Ctrl+Shift+P`, Mac'te `Cmd+Shift+P`), **Flutter: New Project** de, **Download SDK**'yı seç, bitince **Add SDK to PATH**'e bas. Ayrıntısı [Flutter'ın kurulum sayfasında](https://docs.flutter.dev/install/with-vs-code).
4. Android için [Android Studio](https://developer.android.com/studio). İlk açılışta Android araçlarını indirir. Hangi parçaları seçeceğin [Flutter'ın Android sayfasında](https://docs.flutter.dev/platform-integration/android/setup) yazıyor.
5. iPhone için yalnızca Mac'te Xcode. Adımları [Flutter'ın iOS sayfasında](https://docs.flutter.dev/platform-integration/ios/setup).

Programları kurduktan sonra açık terminalleri kapat, yeni bir terminal aç ve bak:

```
git --version
node --version
```

Mobil kısmı da yapacaksan:

```
flutter doctor
flutter doctor --android-licenses
```

**Görmen gereken:** `node --version` 24.12 ya da üstünü yazar. `flutter doctor` listesinde **Flutter** ve kullanacağın platform yeşil olur; kullanmayacağın platformun uyarısını geçebilirsin.

> **Windows kullanıyorsan:** Komutları **Komut İstemi**'nde (cmd) çalıştırman en sorunsuzu. PowerShell "running scripts is disabled" derse [hatalar bölümüne](#10-sık-görülen-hatalar) bak.

## 2. Kodu indir

```
git clone https://github.com/EnginYuvaktas/Learn-Vibe-Coding.git kampus-panosu
cd kampus-panosu
```

Üzerinde çalışıp kendi GitHub hesabında tutmak istiyorsan önce reponun sayfasında **Fork**'a bas, sonra komuttaki adresin yerine kendi kopyanın adresini yaz.

Sonra anahtar kontrolünü aç. Bu, gerçek bir anahtarı ya da ayar dosyasını yanlışlıkla commit etmeni engeller:

```
git config core.hooksPath .githooks
```

**Görmen gereken:** Klasörde `web`, `mobil` ve `firebase.json` durur. Bundan sonra "ana klasör" dediğim yer burası.

## 3. Firebase projeni aç

**Konsolda:**

1. [Firebase konsoluna](https://console.firebase.google.com) Google hesabınla gir ve yeni bir proje oluştur. Google Analytics'e bu uygulamada gerek yok, kapatabilirsin.
2. Sol menüde **Databases & Storage > Firestore** bölümüne gir, **Create database**'e bas.
3. Sürüm sorarsa **Standard**'ı seç. Konum olarak yakın bir yer seç, örneğin `europe-west3` (Frankfurt). Konum sonradan değişmez.
4. **Production mode** ile başla. Bu modda veritabanı kapalı açılır; birazdan bu reponun kurallarını yükleyince uygulamaya açılacak.
5. **Security > Authentication > Sign-in method** bölümünde **Google**'ı aç, bir destek e-postası seç, **Save**'e bas. Giriş ekranında bu adres görünebilir.

**Terminalde,** ana klasörde Firebase aracını kur ve giriş yap. Giriş tarayıcıda açılır; kullanım istatistiği gibi soruları istediğin gibi cevaplayabilirsin.

```
npm install -g firebase-tools
firebase login
```

Klasörü projene bağla. Listeden projeni seç, takma ad sorunca `default` yaz:

```
firebase use --add
```

Projene bir web uygulaması ekle ve ayarını dosyaya yazdır:

```
firebase apps:create WEB "Kampus Panosu"
firebase apps:sdkconfig WEB --out firebase-config.json
```

İlk komut bir Hosting sitesi açmayı önerebilir, kabul et; yayın adresin o olacak. İkinci komut `firebase-config.json` dosyasını oluşturur. Biçimini `firebase-config.ornek.json` dosyasından görebilirsin.

Uygulama bu dosyada bir de `recaptchaSiteKey` satırı bekler. Şimdilik boş olarak ekle:

```
node -e "const f='firebase-config.json',fs=require('fs'),c=JSON.parse(fs.readFileSync(f));c.recaptchaSiteKey='';fs.writeFileSync(f,JSON.stringify(c,null,2))"
```

Son olarak veritabanı kurallarını yükle:

```
firebase deploy --only firestore:rules
```

**Görmen gereken:** Son komut "Deploy complete!" yazar. Konsolda Firestore'un **Rules** sekmesinde `ilanlar` ile başlayan kuralları görürsün.

### Yapay zekâ: ister kur, ister geç

**Kurmazsan** `recaptchaSiteKey` boş kalsın. Giriş, ilan, oy, cevap ve silme çalışır. İkinci el ilanındaki "Üç fotoğraf üret" ve "Fiyat tahmini al" düğmeleri görünür ama hata mesajı verir. Tarayıcının konsolunda reCAPTCHA uyarısı çıkar, geçebilirsin.

**Kurarsan** servisi ve App Check korumasını [Sıfırdan belgesinin 10. bölümündeki](SIFIRDAN.md#10-yapay-zekâ-özellikleri) gibi aç, oluşturduğun anahtarı `recaptchaSiteKey` karşısına yaz. Bu kod **Agent Platform** seçeneğini kullanır, yani Blaze planı gerekir. Kullanılan modellerin adları `ai-ayar.json` dosyasında; bir model kapanırsa oradan değiştirirsin.

Sayfanı yayınlarsan giriş yapan herkes bu düğmeleri senin hesabından kullanır. Kişi başı 3 üretim sınırı yalnızca uygulamanın içinde denetleniyor, bilen biri aşabilir. Kişi başı istek sınırını düşür ve bütçe uyarısı kur.

<details>
<summary>Bu ayarlar neden repoda yok, gizli mi?</summary>

Web ayarındaki `apiKey` bir şifre değildir. Yayınladığın sayfayı açan herkes onu tarayıcısında görebilir. Verini koruyan şey bu anahtarı saklamak değil, `firestore.rules` dosyasındaki kurallardır.

Yine de repoya koymuyoruz, çünkü kodu indiren herkes yanlışlıkla senin veritabanına yazar. Hizmet hesabı dosyaları, `.env` dosyaları ve yapay zekâ servislerinin anahtarları ise gerçekten gizlidir. Onları hiçbir zaman koda ya da repoya koyma.

</details>

## 4. Web uygulamasını çalıştır

```
cd web
npm install
npm run dev
```

**Görmen gereken:** Terminalde `http://localhost:5173` gibi bir adres çıkar. Tarayıcıda aç, Google ile gir ve bir ilan yaz. İlan listede hemen görünür, Firebase konsolunda da `ilanlar` altında belirir.

Durdurmak için terminalde `Ctrl+C`'ye bas.

**Yapay zekâyı kurduysan** düğmeler yayınladığın sayfada çalışır, `localhost` adresinde çalışmaz, çünkü App Check bu adresi tanımaz. Yerelde de denemek istersen:

1. `web/index.html` dosyasında `<head>` satırının altına geçici olarak şunu ekle:

   ```
   <script>self.FIREBASE_APPCHECK_DEBUG_TOKEN = true</script>
   ```

2. Sayfayı yenile, tarayıcının konsolunda yazan belirteci kopyala.
3. Firebase konsolunda **Security > App Check > Apps** bölümünde web uygulamanın menüsünden **Manage debug tokens**'ı aç ve belirteci ekle.
4. İşin bitince satırı ve belirteci sil. Satırı yayınlama, belirteci koda ya da Git'e yazma.

## 5. Mobil uygulamayı çalıştır

Mobil uygulama da senin Firebase projene bağlanır. Bir kez `flutterfire` aracını kur:

```
dart pub global activate flutterfire_cli
```

Sonra ana klasörden `mobil` klasörüne geç ve bağlantıyı kur. Listeden 3. adımda açtığın projeyi seç:

```
cd mobil
flutter pub get
flutterfire configure "--platforms=android,web"
```

Mac'te iPhone için de çalışacaksan son satırda `"--platforms=android,ios,web"` yaz.

Bu komut `firebase_options.dart` ve `google-services.json` gibi dosyaları üretir. Hepsi `.gitignore`'da, repoya girmezler. Google girişini konsolda bu komuttan sonra açtıysan komutu yinele, yoksa giriş bilgileri dosyalara yazılmaz.

**Mac'te iPhone için** Google girişinin iki değerini ayrı bir dosyaya yazdır. Komutları `mobil` klasöründe çalıştır:

```
P=ios/Runner/GoogleService-Info.plist
echo "GOOGLE_CLIENT_ID=$(/usr/libexec/PlistBuddy -c 'Print CLIENT_ID' $P)" > ios/Flutter/GoogleGiris.xcconfig
echo "GOOGLE_REVERSED_CLIENT_ID=$(/usr/libexec/PlistBuddy -c 'Print REVERSED_CLIENT_ID' $P)" >> ios/Flutter/GoogleGiris.xcconfig
```

`GoogleGiris.xcconfig` da `.gitignore`'da. İçinde iki satır olmalı; değerler boşsa Google girişini konsolda aç ve `flutterfire configure` komutunu yinele.

Şimdi çalıştır. Komutun sonundaki dosya, yapay zekâ modellerinin adlarını verir:

```
flutter run --dart-define-from-file=../ai-ayar.json
```

Birden çok cihaz varsa hangisinde açacağını sorar.

**Telefon ya da simülatör olmadan** uygulamayı Chrome'da açabilirsin:

```
flutter run -d chrome --dart-define-from-file=../ai-ayar.json
```

Chrome'da yalnızca listeyi görürsün. Mobil uygulamanın Google girişi ve App Check'i telefon için ayarlandı; tarayıcıda giriş tamamlanmaz, bu yüzden ilan yazma, oy ve yapay zekâ düğmeleri de kullanılamaz. Onları telefonda, simülatörde ya da web uygulamasında dene.

**Görmen gereken:** İlk derleme uzun sürer. Uygulama açılınca web'de yazdığın ilanlar listede görünür. Web'den yeni bir ilan yaz, mobilde kendiliğinden belirsin.

**Google girişi telefonda ek ayar ister.** Android'de uygulamanın SHA-1 imza değerini Firebase konsolunda **Project settings** altındaki Android uygulamana eklersin, sonra `flutterfire configure` komutunu yinelersin. iPhone'un ayarı yukarıdaki iki satırlık dosya. Giriş yapmadan da listeyi okuyabilirsin.

**Telefonda yapay zekâ** Blaze planından başka App Check kaydı da ister. Uygulama ilk açılışta terminale bir hata ayıklama belirteci yazar. Onu Firebase konsolunda **Security > App Check > Apps** bölümünde iPhone ya da Android uygulamanın menüsünden **Manage debug tokens** ile ekle. Belirteci koda ya da Git'e yazma.

## 6. Android telefona kur

Telefonunda Android 7.0 ya da üstü olmalı.

> **Hazır kurulum dosyası:** Dersteki uygulamanın imzalı dosyası (APK) hazırlanıyor. Bağlantısı buraya ve [ana sayfaya](README.md#kurmadan-dene) eklenecek. O dosya dersteki panoya bağlanır, senin projene değil.

Kendi derlediğin uygulamayı kurmanın iki yolu var.

**Kabloyla:** Kendi telefonun için en kolayı.

1. Telefonda **Ayarlar > Telefon hakkında** bölümünde **Yapı numarası**'na yedi kez dokun. Geliştirici seçenekleri açılır.
2. Geliştirici seçeneklerinde **USB hata ayıklama**'yı aç. Menülerin yeri markaya göre değişir.
3. Telefonu bilgisayara bağla, telefonda çıkan soruya izin ver.
4. `mobil` klasöründe çalıştır:

```
flutter run --release --dart-define-from-file=../ai-ayar.json
```

Kabloyu çıkarsan da uygulama telefonda kalır.

**Dosyayla:** Arkadaşına göndermek için. `mobil` klasöründe çalıştır:

```
flutter build apk --dart-define-from-file=../ai-ayar.json
```

Dosya `mobil/build/app/outputs/flutter-apk/app-release.apk` yolunda oluşur. Telefona gönder ve aç. Android, dosyayı açtığın uygulamaya **bilinmeyen uygulama yükleme** izni ister; yalnızca güvendiğin dosya için ver.

- Bu dosya senin Firebase projene bağlıdır. Kuran ve giriş yapan herkes senin panona yazar.
- `--release` ile ya da APK olarak kurulan uygulamada yapay zekâ düğmeleri ayrı bir kayıt ister: Android'de Play Integrity, iPhone'da App Attest. Bunu denemedik. Panonun geri kalanı bundan etkilenmez.
- Dosya deneme imzasıyla gelir. Google Play için [kendi imzanı oluşturman](https://docs.flutter.dev/deployment/android) gerekir.
- Android, geliştiricisi doğrulanmamış uygulamaların kurulumunu ülke ülke kısıtlıyor. 28 Aralık 2026'da Türkiye listede yoktu, dünya geneline 2027'de yayılması planlanıyor. Kabloyla kurulum bundan etkilenmiyor. Öğrenciler için 50 cihaza kadar ücretsiz bir hesap türü de var. Güncel durum [Android'in sayfasında](https://developer.android.com/developer-verification/guides).

## 7. iPhone'da kullan

Şimdilik en kolay yol web sayfasını ana ekrana eklemek. Dersteki uygulamanın TestFlight sürümü dersten sonra planlanıyor, çıkarsa bağlantısı buraya eklenecek.

**Mac'in yoksa:** Kendi derlediğin mobil uygulamayı iPhone'a kuramazsın, ama web uygulamanı ana ekrana ekleyebilirsin. Önce [8. adımdaki](#8-kendi-kopyanı-yayınla) gibi yayınla, adresi iPhone'da Safari'de aç, **Paylaş** düğmesine ve **Ana Ekrana Ekle**'ye dokun.

**Mac'in varsa:** Ücretsiz bir Apple hesabıyla kendi iPhone'una kurabilirsin. iPhone'da iOS 15 ya da üstü olmalı.

1. `mobil` klasöründe Xcode'u aç:

   ```
   open ios/Runner.xcworkspace
   ```

2. Solda **Runner**'ı, sonra **Signing & Capabilities**'i seç. **Team** alanında Apple hesabını ekle ve seç.
3. **Bundle Identifier**'ı kendine özel yap, örneğin `com.adinsoyadin.kampuspanosu`. Aynı ad başkasında olamaz.
4. Ad değiştiği için Firebase bağlantısını yenile, sonra [5. adımdaki](#5-mobil-uygulamayı-çalıştır) `GoogleGiris.xcconfig` komutlarını yinele:

   ```
   flutterfire configure "--platforms=android,ios,web"
   ```

5. iPhone'u kabloyla bağla, **Güven**'e dokun. **Ayarlar > Gizlilik ve Güvenlik > Geliştirici Modu**'nu aç, telefon yeniden başlar.
6. Uygulamayı kur:

   ```
   flutter run --release --dart-define-from-file=../ai-ayar.json
   ```

7. Telefon uygulamayı açmazsa **Ayarlar > Genel > VPN ve Cihaz Yönetimi** bölümünde kendi hesabına güven.

Ücretsiz hesapla kurulan uygulama 7 gün sonra açılmaz olur, aynı komutla yeniden kurarsın. En fazla 3 cihaza kurabilirsin. Xcode, `project.pbxproj` dosyasına Apple ekip kimliğini yazar; o dosyayı commit etme.

**Başkalarına dağıtmak için:** TestFlight ve App Store ücretli [Apple Developer Program](https://developer.apple.com/programs/) üyeliği ister.

## 8. Kendi kopyanı yayınla

Önce web uygulamasını derle:

```
cd web
npm run build
cd ..
```

Sonra ana klasörde yayınla:

```
firebase deploy --only "hosting,firestore:rules"
```

**Görmen gereken:** "Deploy complete!" ve `https://PROJE_KIMLIGIN.web.app` biçiminde bir adres. Bu adres herkese açıktır.

Kodda bir değişiklik yapınca iki komutu yeniden çalıştırman yeter.

## 9. Panonu yönet

Panoyu herkes okur, Google ile giren herkes yazar. Kişi yalnızca kendi ilanını tamamlar ya da siler. Panonun sahibi olarak sana düşenler:

- **Uygunsuz ilanı sen silersin.** Firebase konsolunda Firestore'u aç, `ilanlar` altında kaydı bul ve sil. Web'den ve telefondan kendiliğinden kaybolur. Uygulamada yönetici düğmesi yok.
- **İlanlara kişisel bilgi yazılmasın.** Ad, telefon ve adres herkese görünür. Bunu kullananlara söyle.
- **Panoyu yazmaya kapatmak istersen** `firestore.rules` dosyasında `allow create` ve bütün `allow update` koşullarını `if false;` yap ve kuralları yeniden yükle. Okumak açık kalır.

Kuralların ne yaptığı `firestore.rules` dosyasının içinde Türkçe açıklamalarla yazıyor.

## 10. Sık görülen hatalar

| Ne görüyorsun? | Neden? | Ne yapmalı? |
| --- | --- | --- |
| `running scripts is disabled on this system` | Windows PowerShell betikleri engelliyor. | Komutu Komut İstemi'nde (cmd) çalıştır. PowerShell'de kalmak istersen bir kez `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` çalıştır. |
| `command not found` ya da `is not recognized` | Program kurulmadı ya da terminal kurulumdan önce açılmıştı. | Terminali kapatıp aç. Yine olmazsa programı yeniden kur. |
| `npm install -g` sırasında `EACCES` (Mac, Linux) | Genel klasöre yazma iznin yok. | Komutu başına `sudo` koyarak çalıştır: `sudo npm install -g firebase-tools` |
| `flutterfire` bulunamıyor | Dart araçlarının klasörü PATH'te değil. | Aynı komutu şöyle yaz: `dart pub global run flutterfire_cli:flutterfire configure "--platforms=android,web"` |
| `npm install` sırasında `EBADENGINE` | Node.js eski. | Node.js'in güncel LTS sürümünü kur. |
| `firebase-config.json` bulunamıyor | 3. adımdaki ayar dosyası oluşmadı. | Ana klasörde `firebase apps:sdkconfig WEB --out firebase-config.json` çalıştır. |
| `Property 'recaptchaSiteKey' does not exist` | Ayar dosyasında bu satır yok. | 3. adımdaki `node -e` komutunu ana klasörde çalıştır. |
| "Fiyat tahmini alınamadı" ya da fotoğraf gelmiyor | Yapay zekâ kurulmadı, App Check kaydı eksik ya da servis yoğun. | 3. adımın yapay zekâ kısmına bak. Kurduysan bir dakika sonra yeniden dene. |
| Mobil uygulama Chrome'da "Giriş tamamlanmadı" diyor | Mobil uygulamanın girişi yalnızca telefon için ayarlı. | Girişi telefonda, simülatörde ya da web uygulamasında dene. |
| iPhone'da giriş düğmesi uygulamayı kapatıyor ya da Google sayfası açılmıyor | `GoogleGiris.xcconfig` yok ya da boş. | 5. adımdaki `GoogleGiris.xcconfig` komutlarını çalıştır, uygulamayı yeniden derle. |
| `firebase_options.dart` bulunamıyor | Mobil uygulama projene bağlanmadı. | `mobil` klasöründe `flutterfire configure` çalıştır. |
| `google-services.json is missing` | Android bağlantı dosyası yok. | Aynı komut, platformlar arasında `android` olsun. |
| `Missing or insufficient permissions` | Kurallar yüklenmedi ya da ilan kurallara uymuyor. | Ana klasörde `firebase deploy --only firestore:rules` çalıştır. Giriş yaptığına ve metnin 1-200 karakter olduğuna bak. |
| `auth/unauthorized-domain` | Sayfanın adresi izinli alan adları arasında değil. | Konsolda **Authentication > Settings > Authorized domains** listesine alan adını ekle. |
| Yazma kapalı, hiç ilan eklenmiyor | Kökteki kurallar yazmayı kapatıyor olabilir. | `dersler/01-web-ve-mobil/firestore.rules` dosyasını ana klasöre kopyala ve kuralları yükle. |
| Liste boş, konsolda da `ilanlar` yok | Henüz ilan yazılmadı. | Web'den bir ilan yaz, koleksiyon kendiliğinden oluşur. |
| `No Firebase project` ya da yanlış projeye bağlanıyor | Klasör bir projeye bağlı değil. | Ana klasörde `firebase use --add` ile projeni seç. |
| `cannot load such file -- xcodeproj` (Mac) | `flutterfire` iPhone projesini değiştirmek için bu parçaya ihtiyaç duyuyor. | `sudo gem install xcodeproj` çalıştır, komutu yinele. |
| `Failed to register bundle identifier` (Mac) | Bu ad başka bir hesapta kayıtlı. | Bundle Identifier'ı değiştir, 7. bölümün 3. ve 4. adımlarını yinele. |
| Commit durdu: "Repoya girmemesi gereken şeyler bulundu" | Anahtar kontrolü bir ayar dosyası ya da anahtar gördü. | Yazdığı dosyayı `git restore --staged DOSYA` ile commit'ten çıkar. Anahtar koda yazıldıysa oradan sil. |

Burada olmayan bir hata alırsan repoda **Issues** bölümünden yaz: hangi adımdaydın, hangi komutu çalıştırdın, ne çıktı? Hata metnini yapıştırmadan önce içinde anahtar ya da e-posta kalmadığına bak.

## 11. Sırada ne var?

Pano bilerek küçük tutuldu. Ekleyebileceğin şeyler, kolaydan zora:

- **Arama:** İlan metninde arama kutusu. Yeni bir hizmet gerekmez.
- **Etkinlik tarihi:** Etkinlik ilanlarına tarih alanı, geçmiş etkinlikleri gizleme. Yeni alan eklediğinde `firestore.rules` dosyasını da güncelle.
- **Şikâyet düğmesi:** Uygunsuz ilanı bildirme ve belli sayıda bildirimde gizleme.
- **Benzer soru:** Yeni soru gönderilmeden önce daha önce cevaplanmış benzerini gösterme. İstek metni [Sıfırdan belgesinde](SIFIRDAN.md#10-yapay-zekâ-özellikleri).
- **Kendi fotoğrafın:** Kayıp eşya ilanına telefondan resim ekleme. Küçültülmüş resim ilanın içinde durabilir; büyük dosyalar için Cloud Storage, yani Blaze planı gerekir.
- **Bildirim:** Yeni ilan gelince telefona haber verme. Firebase Cloud Messaging ücretsizdir. Otomatik göndermek için Cloud Functions, yani Blaze planı gerekir. iPhone'da ücretli Apple üyeliği de ister.

Uygulamayı derste gördüğün gibi Claude Code ile geliştirebilirsin; nasıl kurulacağı ve kullanılacağı [Sıfırdan belgesinde](SIFIRDAN.md#6-claude-codeu-kur-ve-tanı). Claude Code ücretli bir Claude aboneliği ya da Console hesabı ister; uygulamayı çalıştırmak için gerekli değildir. Hangi araçla yazarsan yaz, okumadığın kodu yayınlama.

Yaptığını herkesle paylaşmak istersen [katkı notuna](CONTRIBUTING.md) bak.

---

Bu rehber 28 Aralık 2026'da Node.js 24.24, Firebase CLI 16.0, Vite 8.4, Flutter 3.50 ve FlutterFire CLI 1.5 ile hazırlandı. 31 Aralık'ta repodaki koda göre yenilendi. Web uygulaması yapay zekâ kurulmadan, Firebase'in yerel deneme sunucularında sahte bir kullanıcıyla denendi: ilan, oy, cevap ve silme çalıştı. Mobil uygulamanın Chrome'da açılıp listeyi göstermesi de denendi. Yapay zekâ ve iPhone simülatörü ders bilgisayarında çalıştı. Windows, Android telefon, gerçek iPhone ve `GoogleGiris.xcconfig` komutları henüz denenmedi. Kotalar, ücretler ve menü adları değişebilir; güncel hâli için bağlantı verilen sayfalara bak.
