import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'ilan.dart';
import 'tema.dart';

class IlanKarti extends StatefulWidget {
  const IlanKarti({super.key, required this.ilan, required this.kimlik});

  final Ilan ilan;

  // Giren kişinin kimliği; giriş yoksa null.
  final String? kimlik;

  @override
  State<IlanKarti> createState() => _IlanKartiState();
}

class _IlanKartiState extends State<IlanKarti> {
  final _cevap = TextEditingController();
  bool _cevapAcik = false;
  bool _silinsinMi = false;

  @override
  void dispose() {
    _cevap.dispose();
    super.dispose();
  }

  Future<void> _dene(Future<void> islem) async {
    final mesaj = ScaffoldMessenger.of(context);
    try {
      await islem;
    } catch (_) {
      mesaj.showSnackBar(
        const SnackBar(content: Text('Bu işlem yapılamadı. Tekrar dene.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ilan = widget.ilan;
    final kimlik = widget.kimlik;
    final benim = kimlik != null && ilan.sahip == kimlik;
    final oyVerdim = ilan.oyVerenler.contains(kimlik);
    final yazi = Theme.of(context).textTheme;
    final kalin = yazi.bodyMedium!.copyWith(fontWeight: FontWeight.w700);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kategoriRenkleri[ilan.kategori] ?? Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Opacity(
            opacity: ilan.tamamlandi ? 0.6 : 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kategoriler[ilan.kategori] ?? 'Diğer',
                  style: yazi.bodySmall!.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  ilan.metin,
                  style: yazi.bodyMedium!.copyWith(
                    decoration: ilan.tamamlandi
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                if (ilan.fiyat case final fiyat?) Text(fiyat, style: kalin),
                if (ilan.fotograflar.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _Fotograflar(ilan.fotograflar, aciklama: ilan.metin),
                  const SizedBox(height: 4),
                  Text(
                    'Temsili fotoğraf, yapay zekâyla üretildi.',
                    style: yazi.bodySmall,
                  ),
                ],
                if (ilan.cevap case final cevap?) ...[
                  const SizedBox(height: 6),
                  Text('Cevap: $cevap', style: yazi.bodyMedium),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton(
                onPressed: kimlik == null || oyVerdim
                    ? null
                    : () => _dene(oyVer(ilan.id, kimlik)),
                child: Text(
                  '${oyVerdim ? 'Oy verdin' : 'Oy ver'} · ${ilan.oyVerenler.length}',
                ),
              ),
              if (kimlik != null &&
                  ilan.kategori == 'soru' &&
                  ilan.cevap == null &&
                  !_cevapAcik)
                TextButton(
                  onPressed: () => setState(() => _cevapAcik = true),
                  child: const Text('Cevapla'),
                ),
              if (benim && !_silinsinMi) ...[
                TextButton(
                  onPressed: () => _dene(tamamla(ilan.id, !ilan.tamamlandi)),
                  child: Text(ilan.tamamlandi ? 'Tamamlanmadı' : 'Tamamlandı'),
                ),
                TextButton(
                  onPressed: () => setState(() => _silinsinMi = true),
                  child: const Text('Sil'),
                ),
              ],
              if (benim && _silinsinMi) ...[
                Text('Silinsin mi?', style: yazi.bodySmall),
                TextButton(
                  onPressed: () => _dene(ilanSil(ilan.id)),
                  child: const Text('Evet, sil'),
                ),
                TextButton(
                  onPressed: () => setState(() => _silinsinMi = false),
                  child: const Text('Vazgeç'),
                ),
              ],
            ],
          ),
          if (_cevapAcik && ilan.cevap == null) _cevapAlani(yazi),
        ],
      ),
    );
  }

  Widget _cevapAlani(TextTheme yazi) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 8),
      TextField(
        controller: _cevap,
        autofocus: true,
        minLines: 1,
        maxLines: 5,
        maxLength: 300,
        style: yazi.bodyMedium,
        decoration: yaziAlani(zemin: Colors.white)
            .copyWith(hintText: 'Cevabın'),
      ),
      const SizedBox(height: 8),
      ValueListenableBuilder(
        valueListenable: _cevap,
        builder: (_, deger, _) => FilledButton(
          onPressed: deger.text.trim().isEmpty
              ? null
              : () {
                  setState(() => _cevapAcik = false);
                  _dene(cevapla(widget.ilan.id, deger.text.trim()));
                },
          child: const Text('Cevabı paylaş'),
        ),
      ),
    ],
  );
}

// Web ile aynı düzen: tek sayıdaysa ilk fotoğraf tam genişlikte.
class _Fotograflar extends StatelessWidget {
  const _Fotograflar(this.fotograflar, {required this.aciklama});

  final List<Uint8List> fotograflar;
  final String aciklama;

  @override
  Widget build(BuildContext context) {
    final buyuk = fotograflar.length.isOdd ? 1 : 0;
    return Column(
      spacing: 6,
      children: [
        if (buyuk == 1) _resim(0),
        if (fotograflar.length > buyuk)
          Row(
            spacing: 6,
            children: [
              for (var i = buyuk; i < fotograflar.length; i++)
                Expanded(child: _resim(i)),
            ],
          ),
      ],
    );
  }

  Widget _resim(int i) => ClipRRect(
    borderRadius: BorderRadius.circular(10),
    child: AspectRatio(
      aspectRatio: 4 / 3,
      child: Image.memory(
        fotograflar[i],
        fit: BoxFit.cover,
        gaplessPlayback: true,
        semanticLabel: '$aciklama, fotoğraf ${i + 1}',
        errorBuilder: (_, _, _) => const ColoredBox(color: Colors.white54),
      ),
    ),
  );
}
