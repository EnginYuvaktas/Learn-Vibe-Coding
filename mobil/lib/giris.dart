import 'package:firebase_auth/firebase_auth.dart';

final _auth = FirebaseAuth.instance;

// Ekranda ad, e-posta ya da resim göstermiyoruz; yalnızca kullanıcı kimliği gerekiyor.
Stream<String?> kimligiDinle() =>
    _auth.authStateChanges().map((kisi) => kisi?.uid);

Future<void> girisYap() => _auth.signInWithProvider(GoogleAuthProvider());

Future<void> cikisYap() => _auth.signOut();
