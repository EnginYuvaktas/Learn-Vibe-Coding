import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'ana_ekran.dart';
import 'firebase_options.dart';
import 'tema.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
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
