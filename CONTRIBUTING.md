# Katkı

Hata bulduysan, bir özellik eklemek ya da rehberi düzeltmek istiyorsan bekleriz. İlk açık kaynak katkın olması hiç sorun değil.

## Hata ya da fikir

**Issues** bölümünde yeni bir kayıt aç. Hatada şunları yaz: hangi adımdaydın, hangi komutu çalıştırdın, ne bekliyordun, ne oldu? Hangi işletim sistemini kullandığını da ekle.

## Kod göndermek

1. Repoyu **Fork**'la ve [kurulum rehberini](KURULUM.md) izle.
2. Anahtar kontrolünü aç: `git config core.hooksPath .githooks`
3. Ayrı bir dal aç: `git switch -c kisa-bir-ad`
4. Tek bir değişiklik yap ve kendi Firebase projende dene.
5. Dalını gönder ve **Pull request** aç. Ne değişti, nasıl denedin, iki üç cümleyle yaz. Ekran değiştiyse bir resim ekle.

Büyük bir değişiklik düşünüyorsan önce Issues'da konuşalım, emeğin boşa gitmesin.

- Arayüz, alan adları ve açıklamalar Türkçe.
- Veri alanı eklersen web'i, mobili ve `firestore.rules` dosyasını birlikte güncelle.
- Yapay zekâ ile yazdıysan sorun değil, ama gönderdiğin kodu okumuş ve denemiş ol.

## Anahtarlar

Gerçek ayar dosyaları ve anahtarlar repoya girmez. `.gitignore` onları dışarıda tutar, commit'ten önceki kontrol de bir kez daha bakar. Bütün repoyu elle kontrol etmek için:

```
node araclar/anahtar-kontrol.mjs
```

Yanlışlıkla bir anahtar gönderdiysen dosyayı silmek yetmez, geçmişte kalır. Önce anahtarı veren hizmette iptal et ve yenisini oluştur. Bu repoda bir anahtar gördüysen herkese açık bir kayıt açma; reponun **Security** sekmesinden özel olarak bildir.
