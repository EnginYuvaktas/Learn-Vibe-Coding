import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'tema.dart';
import 'yapay_zeka.dart';

const _enCokUretim = 3;

class IkinciElYardimi extends StatefulWidget {
  const IkinciElYardimi({
    super.key,
    required this.kimlik,
    required this.tanim,
    required this.secilenler,
    required this.fotograflariSec,
    required this.fiyat,
    required this.fiyatiSec,
    this.fotografUret = ucFotografUret,
    this.fiyatUret = fiyatTahminEt,
  });

  final String kimlik;
  final String tanim;
  final List<Uint8List> secilenler;
  final ValueChanged<List<Uint8List>> fotograflariSec;
  final String? fiyat;
  final ValueChanged<String?> fiyatiSec;
  final Future<List<Uint8List>> Function(String) fotografUret;
  final Future<String?> Function(String) fiyatUret;

  @override
  State<IkinciElYardimi> createState() => _IkinciElYardimiState();
}

class _IkinciElYardimiState extends State<IkinciElYardimi> {
  late int _uretim = _uretimiOku();

  // null: henüz istenmedi. Liste boşsa hiç fotoğraf gelmedi.
  List<Uint8List>? _gelenler;
  bool _uretiliyor = false;
  bool _fiyatBekliyor = false;
  String? _tahmin;
  String? _not;

  // Üretim sayısı bu telefonda durur.
  File get _sayac =>
      File('${Directory.systemTemp.path}/fotograf-uretimi-${widget.kimlik}');

  int _uretimiOku() {
    try {
      return int.parse(_sayac.readAsStringSync());
    } on Exception {
      return 0;
    }
  }

  void _uretimiYaz() {
    try {
      _sayac.writeAsStringSync('$_uretim', flush: true);
    } on FileSystemException {
      // Yazılamazsa sayı yalnızca bu açılışta geçerli olur.
    }
  }

  Future<void> _fotografIste() async {
    widget.fotograflariSec([]);
    setState(() {
      _uretiliyor = true;
      _gelenler = null;
    });
    var gelenler = <Uint8List>[];
    try {
      gelenler = await widget.fotografUret(widget.tanim);
    } catch (_) {
      // Aşağıda "Servis şu an yoğun" yazar.
    }
    // Hiç fotoğraf gelmediyse üretim hakkı eksilmez.
    if (gelenler.isNotEmpty) {
      _uretim++;
      _uretimiYaz();
    }
    if (!mounted) return;
    setState(() {
      _uretiliyor = false;
      _gelenler = gelenler;
    });
  }

  Future<void> _fiyatIste() async {
    widget.fiyatiSec(null);
    setState(() {
      _fiyatBekliyor = true;
      _tahmin = null;
      _not = null;
    });
    String? tahmin, not;
    try {
      tahmin = await widget.fiyatUret(widget.tanim);
      if (tahmin == null) not = 'Ürün hakkında biraz daha bilgi ver.';
    } catch (hata) {
      debugPrint('Fiyat alınamadı: $hata');
      not = 'Fiyat tahmini alınamadı. Tekrar dene.';
    }
    if (!mounted) return;
    setState(() {
      _fiyatBekliyor = false;
      _tahmin = tahmin;
      _not = not;
    });
  }

  void _degistir(Uint8List veri) => widget.fotograflariSec(
    widget.secilenler.contains(veri)
        ? [
            for (final f in widget.secilenler)
              if (f != veri) f,
          ]
        : [...widget.secilenler, veri],
  );

  @override
  Widget build(BuildContext context) {
    final yazi = Theme.of(context).textTheme;
    final kalan = _enCokUretim - _uretim;
    final tanimVar = widget.tanim.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton(
              style: acikDugme,
              onPressed: tanimVar && !_uretiliyor && kalan > 0
                  ? _fotografIste
                  : null,
              child: Text(
                _uretiliyor ? 'Fotoğraflar üretiliyor' : 'Üç fotoğraf üret',
              ),
            ),
            Text(
              kalan > 0 ? '$kalan üretim hakkın var' : 'Üretim hakkın bitti',
              style: yazi.bodySmall,
            ),
          ],
        ),
        if (_uretiliyor || _gelenler != null) ...[
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              for (var i = 0; i < 3; i++) Expanded(child: _kare(i, yazi)),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _uretiliyor
                ? 'Üç fotoğraf hazırlanıyor, yarım dakika kadar sürer.'
                : _gelenler!.isNotEmpty
                ? 'Yapay zekâyla üretildi. İlana eklemek istediklerini seç.'
                : 'Servis şu an yoğun. Biraz sonra tekrar dene, üretim '
                      'hakkın eksilmedi.',
            style: yazi.bodySmall,
          ),
        ],
        const SizedBox(height: 8),
        FilledButton(
          style: acikDugme,
          onPressed: tanimVar && !_fiyatBekliyor ? _fiyatIste : null,
          child: Text(
            _fiyatBekliyor ? 'Fiyat hesaplanıyor' : 'Fiyat tahmini al',
          ),
        ),
        if (_tahmin case final tahmin?)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text('$tahmin, ilana ekle', style: yazi.bodyMedium),
            value: widget.fiyat == tahmin,
            onChanged: (secili) =>
                widget.fiyatiSec(secili == true ? tahmin : null),
          ),
        if (_not case final not?)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(not, style: yazi.bodyMedium),
          ),
      ],
    );
  }

  Widget _kare(int i, TextTheme yazi) {
    final veri = _gelenler?.elementAtOrNull(i);
    if (veri == null) {
      return AspectRatio(
        aspectRatio: 4 / 3,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: zeminRengi,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: _uretiliyor
                ? const SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  )
                : Text('Gelmedi', style: yazi.bodySmall),
          ),
        ),
      );
    }
    final secili = widget.secilenler.contains(veri);
    return Semantics(
      button: true,
      selected: secili,
      label: 'Üretilen fotoğraf ${i + 1}',
      child: GestureDetector(
        onTap: () => _degistir(veri),
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            border: Border.all(
              color: secili ? anaRenk : Colors.transparent,
              width: 3,
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Image.memory(veri, fit: BoxFit.cover),
                ),
              ),
              Text(
                secili ? 'Seçildi' : 'Seç',
                style: yazi.bodySmall!.copyWith(
                  color: secili ? anaRenk : null,
                  fontWeight: secili ? FontWeight.w600 : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
