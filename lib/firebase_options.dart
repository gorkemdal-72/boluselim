import 'package:firebase_core/firebase_core.dart';

// shortcut: placeholder for the local emulator; `flutterfire configure` overwrites this file with the real project.
class DefaultFirebaseOptions {
  static const currentPlatform = FirebaseOptions(
    apiKey: 'demo',
    appId: '1:1:web:1',
    messagingSenderId: '1',
    projectId: 'demo-boluselim',
    authDomain: 'localhost',
  );
}
