import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'sign_in.dart';

/// Shown until the user opens the link we emailed; firestore.rules require a verified email.
class VerifyEmailScreen extends StatelessWidget {
  const VerifyEmailScreen({super.key});

  Future<void> _run(BuildContext context, Future<String?> Function(User user) action) async {
    String? text;
    try {
      text = await action(FirebaseAuth.instance.currentUser!);
    } catch (e) {
      text = authErrorText(e);
    }
    if (text != null && context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(
              '${FirebaseAuth.instance.currentUser?.email} adresine doğrulama bağlantısı gönderdik. '
              'Bağlantıya tıkla, sonra buraya dön.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              // The token goes first: reload() opens the home screen, which needs the verified claim already in it.
              onPressed: () => _run(context, (user) async {
                await user.getIdToken(true);
                await user.reload();
                return FirebaseAuth.instance.currentUser!.emailVerified ? null : 'E-postan henüz doğrulanmamış';
              }),
              child: const Text('Doğruladım'),
            ),
            TextButton(
              onPressed: () => _run(context, (user) async {
                await user.sendEmailVerification();
                return 'Bağlantı tekrar gönderildi';
              }),
              child: const Text('Tekrar gönder'),
            ),
            TextButton(onPressed: FirebaseAuth.instance.signOut, child: const Text('Çıkış yap')),
          ]),
        ),
      ),
    );
  }
}
