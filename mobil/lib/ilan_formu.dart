import 'package:flutter/material.dart';

import 'ilan.dart';
import 'tema.dart';

class IlanFormu extends StatefulWidget {
  const IlanFormu({super.key, required this.paylas});

  final Future<void> Function(String kategori, String metin) paylas;

  @override
  State<IlanFormu> createState() => _IlanFormuState();
}

// Liste kayınca yazılan metin kaybolmasın diye form canlı tutulur.
class _IlanFormuState extends State<IlanFormu>
    with AutomaticKeepAliveClientMixin {
  final _metin = TextEditingController();
  bool _soruMu = true;
  String _tur = 'etkinlik';
  bool _bekliyor = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _metin.dispose();
    super.dispose();
  }

  Future<void> _gonder() async {
    final mesaj = ScaffoldMessenger.of(context);
    FocusScope.of(context).unfocus();
    setState(() => _bekliyor = true);
    try {
      await widget.paylas(_soruMu ? 'soru' : _tur, _metin.text.trim());
      _metin.clear();
    } catch (_) {
      mesaj.showSnackBar(
        const SnackBar(
          content: Text('Paylaşılamadı. Bağlantını denetleyip tekrar dene.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _bekliyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final yazi = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _soruIlan(yazi),
          const SizedBox(height: 14),
          if (!_soruMu) ...[
            Text('İlanın türü', style: yazi.bodyMedium),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final tur in ['etkinlik', 'kayip', 'ikinciel'])
                  _turDugmesi(tur, yazi),
              ],
            ),
            const SizedBox(height: 14),
          ],
          Text(_soruMu ? 'Sorun' : 'İlanın', style: yazi.bodyMedium),
          const SizedBox(height: 4),
          TextField(
            controller: _metin,
            enabled: !_bekliyor,
            minLines: 2,
            maxLines: 5,
            maxLength: 200,
            style: yazi.bodyMedium,
            decoration: yaziAlani(zemin: formAlaniRengi),
          ),
          const SizedBox(height: 14),
          ValueListenableBuilder(
            valueListenable: _metin,
            builder: (_, deger, _) => FilledButton(
              style: anaDugme,
              onPressed: _bekliyor || deger.text.trim().isEmpty
                  ? null
                  : _gonder,
              child: Text(_bekliyor ? 'Paylaşılıyor' : 'Paylaş'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _soruIlan(TextTheme yazi) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: zeminRengi,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        for (final (ad, soru) in [('Soru sor', true), ('İlan ver', false)])
          Expanded(
            child: _Secenek(
              secili: _soruMu == soru,
              dokununca: () => setState(() => _soruMu = soru),
              renk: _soruMu == soru ? Colors.white : zeminRengi,
              kose: 9,
              child: Text(
                ad,
                textAlign: TextAlign.center,
                style: yazi.bodyMedium!.copyWith(
                  fontWeight: FontWeight.w600,
                  color: _soruMu == soru ? anaRenk : yaziRengi,
                ),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _turDugmesi(String tur, TextTheme yazi) => _Secenek(
    secili: _tur == tur,
    dokununca: () => setState(() => _tur = tur),
    renk: kategoriRenkleri[tur]!,
    kose: 99,
    cerceve: _tur == tur ? yaziRengi : kategoriRenkleri[tur]!,
    child: Text(
      kategoriler[tur]!,
      style: yazi.bodyMedium!.copyWith(
        fontWeight: _tur == tur ? FontWeight.w600 : null,
      ),
    ),
  );
}

class _Secenek extends StatelessWidget {
  const _Secenek({
    required this.secili,
    required this.dokununca,
    required this.renk,
    required this.kose,
    required this.child,
    this.cerceve,
  });

  final bool secili;
  final VoidCallback dokununca;
  final Color renk;
  final double kose;
  final Color? cerceve;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: secili,
    button: true,
    child: Material(
      color: renk,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kose),
        side: cerceve == null
            ? BorderSide.none
            : BorderSide(color: cerceve!, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: dokununca,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: child,
        ),
      ),
    ),
  );
}
