import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

const kategoriler = {
  'soru': 'Soru',
  'etkinlik': 'Etkinlik',
  'kayip': 'Kayıp eşya',
  'ikinciel': 'İkinci el',
};

const _jpegBasi = 'data:image/jpeg;base64,';

class Ilan {
  Ilan({
    required this.id,
    required this.kategori,
    required this.metin,
    required this.sahip,
    required this.oyVerenler,
    required this.tamamlandi,
    required this.olusturuldu,
    required this.fotograflar,
    required this.fiyat,
    required this.cevap,
  });

  // Eski kayıtlarda bazı alanlar olmayabilir.
  factory Ilan.kayittan(QueryDocumentSnapshot<Map<String, dynamic>> kayit) {
    final v = kayit.data();
    return Ilan(
      id: kayit.id,
      kategori: v['kategori'] as String? ?? '',
      metin: v['metin'] as String? ?? '',
      sahip: v['sahip'] as String?,
      oyVerenler: List<String>.from(v['oyVerenler'] as List? ?? const []),
      tamamlandi: v['tamamlandi'] as bool? ?? false,
      olusturuldu: v['olusturuldu'] as Timestamp?,
      // Yalnızca ilanın içinde duran JPEG'leri göster, dış adres açma.
      fotograflar: [
        for (final f in v['fotograflar'] as List? ?? const []) ?_coz(f),
      ],
      fiyat: v['fiyat'] as String?,
      cevap: v['cevap'] as String?,
    );
  }

  final String id;
  final String kategori;
  final String metin;
  final String? sahip;
  final List<String> oyVerenler;
  final bool tamamlandi;
  final Timestamp? olusturuldu;
  final List<Uint8List> fotograflar;
  final String? fiyat;
  final String? cevap;
}

// Bozuk bir fotoğraf bütün listeyi durdurmasın.
Uint8List? _coz(Object? yazi) {
  if (yazi is! String || !yazi.startsWith(_jpegBasi)) return null;
  try {
    return base64Decode(yazi.substring(_jpegBasi.length));
  } on FormatException {
    return null;
  }
}

final _ilanlar = FirebaseFirestore.instance.collection('ilanlar');

// Önce oy, sonra yenilik. Sunucu zamanı gelmemiş ilan en yeni sayılır.
int _sirala(Ilan a, Ilan b) {
  final oy = b.oyVerenler.length.compareTo(a.oyVerenler.length);
  if (oy != 0) return oy;
  final aZaman = a.olusturuldu, bZaman = b.olusturuldu;
  if (aZaman == null || bZaman == null) {
    return (aZaman == null ? 0 : 1) - (bZaman == null ? 0 : 1);
  }
  return bZaman.compareTo(aZaman);
}

Stream<List<Ilan>> ilanlariDinle() => _ilanlar.snapshots().map(
  (sonuc) => sonuc.docs.map(Ilan.kayittan).toList()..sort(_sirala),
);

// Herkes yalnızca kendini, bir kez ekler. Aynı kural firestore.rules dosyasında da var.
Future<void> oyVer(String id, String kimlik) => _ilanlar.doc(id).update({
  'oyVerenler': FieldValue.arrayUnion([kimlik]),
});

Future<void> tamamla(String id, bool tamamlandi) =>
    _ilanlar.doc(id).update({'tamamlandi': tamamlandi});

typedef YeniIlan = ({
  String kategori,
  String metin,
  List<Uint8List> fotograflar,
  String? fiyat,
});

Future<void> ilanEkle(YeniIlan ilan, String kimlik) => _ilanlar.add({
  'kategori': ilan.kategori,
  'metin': ilan.metin,
  'sahip': kimlik,
  'oyVerenler': <String>[],
  'tamamlandi': false,
  'olusturuldu': FieldValue.serverTimestamp(),
  if (ilan.fotograflar.isNotEmpty)
    'fotograflar': [
      for (final f in ilan.fotograflar) _jpegBasi + base64Encode(f),
    ],
  'fiyat': ?ilan.fiyat,
});

Future<void> cevapla(String id, String cevap) =>
    _ilanlar.doc(id).update({'cevap': cevap});

Future<void> ilanSil(String id) => _ilanlar.doc(id).delete();
