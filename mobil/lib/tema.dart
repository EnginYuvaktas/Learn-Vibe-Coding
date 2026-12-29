import 'package:flutter/material.dart';

// Renkler ve ölçüler web ile aynı: TASARIM.md
const zeminRengi = Color(0xFFE9EDF8);
const yaziRengi = Color(0xFF1C2340);
const anaRenk = Color(0xFF3446C9);

const kategoriRenkleri = {
  'soru': Color(0xFFCFDCFF),
  'etkinlik': Color(0xFFFFE08F),
  'kayip': Color(0xFFFFCFC4),
  'ikinciel': Color(0xFFC3EBCF),
};

const _yaziTipi = '.AppleSystemUIFontRounded';
const _dugmeYazisi = TextStyle(
  fontFamily: _yaziTipi,
  fontSize: 17,
  fontWeight: FontWeight.w600,
  letterSpacing: 0,
);

final tema = ThemeData(
  fontFamily: _yaziTipi,
  colorScheme: ColorScheme.fromSeed(
    seedColor: anaRenk,
    primary: anaRenk,
    onSurface: yaziRengi,
  ),
  scaffoldBackgroundColor: zeminRengi,
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: yaziRengi,
      disabledBackgroundColor: Colors.white54,
      disabledForegroundColor: yaziRengi.withValues(alpha: 0.6),
      textStyle: _dugmeYazisi,
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: yaziRengi,
      textStyle: _dugmeYazisi.copyWith(
        fontSize: 15,
        decoration: TextDecoration.underline,
      ),
    ),
  ),
  textTheme: const TextTheme(
    headlineMedium: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w800,
      letterSpacing: 0,
    ),
    bodyMedium: TextStyle(fontSize: 17, height: 1.4, letterSpacing: 0),
    bodySmall: TextStyle(fontSize: 15, height: 1.4, letterSpacing: 0),
  ),
);

const formAlaniRengi = Color(0xFFF0F2FA);

final anaDugme = FilledButton.styleFrom(
  backgroundColor: anaRenk,
  foregroundColor: Colors.white,
  disabledBackgroundColor: anaRenk.withValues(alpha: 0.55),
  disabledForegroundColor: Colors.white,
);

InputDecoration yaziAlani({required Color zemin}) => InputDecoration(
  filled: true,
  fillColor: zemin,
  counterText: '',
  contentPadding: const EdgeInsets.all(12),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide.none,
  ),
);

final acikDugme = FilledButton.styleFrom(
  backgroundColor: zeminRengi,
  foregroundColor: anaRenk,
  disabledBackgroundColor: zeminRengi.withValues(alpha: 0.6),
  disabledForegroundColor: anaRenk.withValues(alpha: 0.5),
);
