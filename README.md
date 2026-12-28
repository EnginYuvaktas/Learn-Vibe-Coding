# Learn-Vibe-Coding
Learnin coding with AI code agents

Bu repoda Engin Yuvaktaş'ın vibe coding derslerinin kodu, sunumları ve notları var. İlk dersin uygulaması **Kampüs Panosu**. Kod açık: indir, kendi kopyanı kur, geliştir.

**[Kurulum rehberine git](KURULUM.md)**

## Kampüs Panosu

Kampüsteki sorular, etkinlikler, kayıp eşyalar ve ikinci el ilanları için ortak bir pano. Bir web uygulaması ve bir mobil uygulama aynı veritabanını kullanır: web'de yazılan ilan telefonda anında görünür. Kodu 29 Aralık 2026'daki çevrim içi derste Claude Code ile canlı yazılıyor.

> **Durum:** Uygulamanın kodu, yani `web` ve `mobil` klasörleri, ders bitince eklenecek.

- Kategori seçip ilan yazarsın: soru, etkinlik, kayıp eşya ya da ikinci el.
- İlanlara oy verirsin, çok oy alan üste çıkar.
- Cevaplanan, bulunan ya da satılan ilan tamamlandı diye işaretlenir.
- Liste web'de ve mobilde kendiliğinden güncellenir.

## Kurmadan dene

Kod yazmadan yalnızca uygulamayı görmek istersen:

| Nerede? | Nasıl? |
| --- | --- |
| Web | Dersteki panonun adresi yayınlanınca buraya eklenecek. |
| Android | İmzalı kurulum dosyası hazırlanıyor, bağlantısı buraya gelecek. |
| iPhone | Şimdilik web sayfasını ana ekrana ekle: Safari'de **Paylaş**, sonra **Ana Ekrana Ekle**. TestFlight sürümü dersten sonra planlanıyor. |

## Kendi kopyanı kur

**[Kurulum rehberi](KURULUM.md)** her şeyi baştan anlatıyor: gerekenler, Firebase projesi, web, mobil, Android'e ve iPhone'a kurma, yayınlama ve sık görülen hatalar. Windows, Mac ve Linux için yazıldı; ücretsiz bir Google hesabı yeter. Mobil uygulamayı kendi derlemenle iPhone'a kurmak için Mac gerekir.

Herkes kendi Firebase projesini açar. Bu repoda gerçek ayar dosyası ya da anahtar yoktur.

## Nasıl yapıldı?

| Parça | Teknoloji |
| --- | --- |
| Web uygulaması | React, TypeScript, Vite |
| Mobil uygulama | Flutter |
| Veritabanı | Firebase Firestore |
| Yayın | Firebase Hosting |

İlanlar Firestore'da `ilanlar` koleksiyonunda durur:

| Alan | Tür | Açıklama |
| --- | --- | --- |
| `kategori` | yazı | `soru`, `etkinlik`, `kayip` ya da `ikinciel` |
| `metin` | yazı | 1-200 karakter |
| `oy` | sayı | 0'dan başlar, her oyda bir artar |
| `tamamlandi` | doğru/yanlış | `false` ile başlar; cevaplandı, bulundu ya da satıldı |
| `olusturuldu` | zaman | Sunucunun saati |

Kimin ne yazabileceğini `firestore.rules` belirler: herkes okur, yalnızca düzgün ilanlar eklenir, uygulamadan silme yoktur.

## Klasörler

```
web/                         web uygulaması (ders bitince)
mobil/                       Flutter uygulaması (ders bitince)
dersler/                     ders notları ve sunumlar
araclar/                     commit'ten önce anahtar arayan kontrol
firebase.json                Firebase yayın ayarı
firestore.rules              veritabanı kuralları (ders bitince)
firebase-config.ornek.json   ayar dosyasının örneği
KURULUM.md                   kurulum rehberi
```

Ders notları ve sunumlar [dersler](dersler/README.md) klasöründe.

## Katkı ve lisans

Hata bildirmek ya da özellik eklemek için [katkı notuna](CONTRIBUTING.md) bak. Kod ve ders notları [MIT lisansı](LICENSE) ile paylaşılır: kullanabilir, değiştirebilir ve dağıtabilirsin, lisans metnini koruman yeter.
