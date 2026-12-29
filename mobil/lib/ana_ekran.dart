import 'package:flutter/material.dart';

import 'giris.dart';
import 'ilan.dart';
import 'ilan_formu.dart';
import 'ilan_karti.dart';
import 'tema.dart';

class AnaEkran extends StatefulWidget {
  const AnaEkran({super.key});

  @override
  State<AnaEkran> createState() => _AnaEkranState();
}

class _AnaEkranState extends State<AnaEkran> {
  final _ilanlar = ilanlariDinle();
  final _kimlik = kimligiDinle();

  // null: Tümü
  String? _suzgec;

  Future<void> _giris() async {
    final mesaj = ScaffoldMessenger.of(context);
    try {
      await girisYap();
    } catch (_) {
      mesaj.showSnackBar(
        const SnackBar(content: Text('Giriş tamamlanmadı. Tekrar dene.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _kimlik,
    builder: (context, kimlik) => _pano(
      kimlik.data,
      girisBelli: kimlik.connectionState == ConnectionState.active,
    ),
  );

  Widget _pano(String? kimlik, {required bool girisBelli}) {
    final yazi = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: StreamBuilder(
          stream: _ilanlar,
          builder: (context, sonuc) {
            final ilanlar = sonuc.data
                ?.where((i) => _suzgec == null || i.kategori == _suzgec)
                .toList();
            return ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Kampüs Panosu', style: yazi.headlineMedium),
                    if (kimlik != null)
                      const FilledButton(
                        onPressed: cikisYap,
                        child: Text('Çıkış yap'),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                if (girisBelli && kimlik == null) _girisAlani(yazi),
                if (kimlik != null)
                  IlanFormu(
                    paylas: (kategori, metin) => ilanEkle(
                      kategori: kategori,
                      metin: metin,
                      kimlik: kimlik,
                    ),
                  ),
                const SizedBox(height: 16),
                _suzgecler(),
                const SizedBox(height: 16),
                if (sonuc.hasError)
                  const Text('İlanlar okunamadı. Uygulamayı yeniden aç.')
                else if (ilanlar == null)
                  const Text('İlanlar yükleniyor.')
                else if (ilanlar.isEmpty)
                  const Text('Burada henüz ilan yok.')
                else
                  for (final ilan in ilanlar)
                    Padding(
                      key: ValueKey(ilan.id),
                      padding: const EdgeInsets.only(bottom: 12),
                      child: IlanKarti(ilan: ilan, kimlik: kimlik),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _suzgecler() => Wrap(
    spacing: 8,
    children: [
      for (final (deger, ad) in [
        (null, 'Tümü'),
        for (final k in kategoriler.entries) (k.key, k.value),
      ])
        Semantics(
          selected: _suzgec == deger,
          child: FilledButton(
            style: _suzgec == deger ? anaDugme : null,
            onPressed: () => setState(() => _suzgec = deger),
            child: Text(ad),
          ),
        ),
    ],
  );

  Widget _girisAlani(TextTheme yazi) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: anaRenk,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text(
          'Panoyu herkes okur. Soru sormak, ilan yazmak ve oy vermek için giriş yap.',
          style: yazi.bodyMedium!.copyWith(color: Colors.white),
        ),
        FilledButton(
          onPressed: _giris,
          child: const Text('Google ile giriş yap'),
        ),
      ],
    ),
  );
}
