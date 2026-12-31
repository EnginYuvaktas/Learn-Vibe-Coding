import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'ana_ekran.dart';
import 'firebase_options.dart';
import 'tema.dart';

// Yalnızca denemede kullanılır, komutla verilir; koda yazma.
const _denemeBelirteci = bool.hasEnvironment('APP_CHECK_BELIRTECI')
    ? String.fromEnvironment('APP_CHECK_BELIRTECI')
    : null;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // App Check, yapay zekâ isteklerinin bu uygulamadan geldiğini doğrular.
  // Tarayıcı için ayarlanmadı; orada atlanır, yoksa uygulama açılmaz.
  if (!kIsWeb) {
    await FirebaseAppCheck.instance.activate(
      providerApple: kDebugMode
          ? const AppleDebugProvider(debugToken: _denemeBelirteci)
          : const AppleAppAttestProvider(),
      providerAndroid: kDebugMode
          ? const AndroidDebugProvider(debugToken: _denemeBelirteci)
          : const AndroidPlayIntegrityProvider(),
    );
  }
  runApp(const KampusPanosuApp());
}

class KampusPanosuApp extends StatelessWidget {
  const KampusPanosuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kampüs Panosu',
      debugShowCheckedModeBanner: false,
      theme: tema,
      home: const AnaEkran(),
    );
  }
}
