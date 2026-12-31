# Learn-Vibe-Coding
Learnin coding with AI code agents

Bu repoda Engin Yuvaktaş'ın vibe coding derslerinin kodu, sunumları ve notları var. İlk dersin uygulaması **Kampüs Panosu**. Kod açık: indir, kendi kopyanı kur, geliştir.

Nereden başlamalısın?

- **Aynısını baştan kendin yapmak istiyorsan:** [Sıfırdan Kampüs Panosu](SIFIRDAN.md). Hesaplar, izinler, terminal, Claude Code ve dersteki bütün adımlar.
- **Hazır kodu indirip çalıştırmak istiyorsan:** [Kurulum rehberi](KURULUM.md).

## Kampüs Panosu

Kampüsteki sorular, etkinlikler, kayıp eşyalar ve ikinci el ilanları için ortak bir pano. Bir web uygulaması ve bir mobil uygulama aynı veritabanını kullanır: web'de yazılan ilan telefonda anında görünür. 29 Aralık 2026'daki çevrim içi derste Claude Code ile canlı yazıldı.

- Panoyu herkes okur. Google ile girince yazarsın: soru, etkinlik, kayıp eşya ya da ikinci el.
- Her ilana bir oy verirsin, çok oy alan üste çıkar.
- Bir soruya cevap yazar, kendi ilanını tamamlandı diye işaretler ya da silersin.
- İkinci el ilanı için yapay zekâya üç fotoğraf ürettirir, fiyat tahmini alırsın.
- Liste web'de ve mobilde kendiliğinden güncellenir.

## Kurmadan dene

Kod yazmadan yalnızca uygulamayı görmek istersen:

| Nerede? | Nasıl? |
| --- | --- |
| Web | Dersteki panonun adresi yayınlanınca buraya eklenecek. |
| Android | İmzalı kurulum dosyası hazırlanıyor, bağlantısı buraya gelecek. |
| iPhone | Şimdilik web sayfasını ana ekrana ekle: Safari'de **Paylaş**, sonra **Ana Ekrana Ekle**. TestFlight sürümü dersten sonra planlanıyor. |

## Kendi kopyanı kur

**[Kurulum rehberi](KURULUM.md)** her şeyi baştan anlatıyor: gerekenler, Firebase projesi, web, mobil, Android'e ve iPhone'a kurma, yayınlama ve sık görülen hatalar. Windows, Mac ve Linux için yazıldı; ücretsiz bir Google hesabı yeter, yalnızca yapay zekâ özellikleri kart isteyen bir plan ister. Mobil uygulamayı kendi derlemenle iPhone'a kurmak için Mac gerekir.

Herkes kendi Firebase projesini açar. Bu repoda gerçek ayar dosyası ya da anahtar yoktur.

## Nasıl yapıldı?

| Parça | Teknoloji |
| --- | --- |
| Web uygulaması | React, TypeScript, Vite |
| Mobil uygulama | Flutter |
| Veritabanı | Firebase Firestore |
| Giriş | Firebase Authentication, Google ile |
| Yapay zekâ | Firebase AI Logic, App Check ile |
| Yayın | Firebase Hosting |

İlanlar Firestore'da `ilanlar` koleksiyonunda durur:

| Alan | Tür | Açıklama |
| --- | --- | --- |
| `kategori` | yazı | `soru`, `etkinlik`, `kayip` ya da `ikinciel` |
| `metin` | yazı | 1-200 karakter |
| `sahip` | yazı | İlanı yazanın kullanıcı kimliği |
| `oyVerenler` | liste | Oy verenlerin kimlikleri; oy sayısı bu listenin uzunluğu |
| `tamamlandi` | doğru/yanlış | `false` ile başlar; cevaplandı, bulundu ya da satıldı |
| `olusturuldu` | zaman | Sunucunun saati |
| `fotograflar` | liste | İsteğe bağlı, en çok 3 küçük JPEG |
| `fiyat` | yazı | İsteğe bağlı fiyat aralığı |
| `cevap` | yazı | Yalnızca sorularda, bir kez yazılır |

Kimin ne yazabileceğini `firestore.rules` belirler: herkes okur, giren kişi yazar, herkes yalnızca kendi ilanını tamamlar ya da siler.

## Klasörler

```
web/                         web uygulaması
mobil/                       Flutter uygulaması
dersler/                     ders notları ve sunumlar
araclar/                     commit'ten önce anahtar arayan kontrol
firebase.json                Firebase yayın ayarı
firestore.rules              veritabanı kuralları
ai-ayar.json                 kullanılan yapay zekâ modellerinin adları
TASARIM.md                   derste seçilen tasarımın kuralları
taslaklar.html               derste karşılaştırılan iki tasarım taslağı
firebase-config.ornek.json   ayar dosyasının örneği
SIFIRDAN.md                  dersteki uygulamayı baştan yapma
KURULUM.md                   hazır kodu çalıştırma
```

Ders notları ve sunumlar [dersler](dersler/README.md) klasöründe.

## Katkı ve lisans

Hata bildirmek ya da özellik eklemek için [katkı notuna](CONTRIBUTING.md) bak. Kod ve ders notları [MIT lisansı](LICENSE) ile paylaşılır: kullanabilir, değiştirebilir ve dağıtabilirsin, lisans metnini koruman yeter.
