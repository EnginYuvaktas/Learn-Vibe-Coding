# Tasarım kuralları

Seçilen taslak: B, renkli kartlar. Web ve mobil bu kurallara uyar.

## Görünüm

- Zemin `#e9edf8`, yazı `#1c2340`, ana renk `#3446c9`. Form ve ikincil düğmeler beyaz.
- Her kategorinin kart rengi: Soru `#cfdcff`, Etkinlik `#ffe08f`, Kayıp eşya `#ffcfc4`, İkinci el `#c3ebcf`. Kategori adı kartta her zaman yazar.
- Yazı tipi: yuvarlak sistem yazısı (`ui-rounded`), yoksa cihazın kendi yazısı. Metin 17, başlık 28, en küçük yazı 15 piksel.
- Kart ve form köşesi 16 piksel, düğmeler tam yuvarlak. Gölge, renk geçişi ve süs simgesi yok.
- İlanlar geniş ekranda yan yana, telefonda tek sütun.

## Ekranlar

- Girişten önce: pano okunur; üstte mavi alanda kısa açıklama ve "Google ile giriş yap" düğmesi.
- Girişten sonra: sağ üstte "Çıkış yap", altında yazma formu, sonra ilanlar. Kişinin adı, e-postası ve resmi gösterilmez.
- Yazma: önce "Soru sor" ya da "İlan ver". İlanda tür seçilir: Etkinlik, Kayıp eşya, İkinci el. Sonra metin ve "Paylaş".
- Kart: kategori, metin, varsa fiyat, fotoğraf ve cevap; altta "Oy ver" ve oy sayısı.

## Yapay zekâ (yalnızca ikinci el ilanında)

- "Üç fotoğraf üret": üç fotoğraf yan yana gelir, kişi istediklerini seçer. Beklerken gösterge, düğmenin yanında kalan üretim hakkı görünür.
- Kartta üretilen fotoğrafın altında "Temsili fotoğraf, yapay zekâyla üretildi." yazar.
- "Fiyat tahmini al": sonuç "Tahmini 250-400 TL" biçiminde bir aralıktır; ilana eklenip eklenmeyeceğini kişi seçer.
- Ürün anlaşılmazsa fiyat yerine hangi bilginin eksik olduğu yazar.
