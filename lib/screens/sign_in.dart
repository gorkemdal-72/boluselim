import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../theme.dart';

/// Turkish text for an auth failure, or null when the user just closed the Google window.
String? authErrorText(Object e) {
  if (e is GoogleSignInException) {
    return e.code == GoogleSignInExceptionCode.canceled ? null : 'Google ile giriş yapılamadı';
  }
  if (e is! FirebaseAuthException) return 'Bir hata oluştu, tekrar dene';
  return switch (e.code) {
    'popup-closed-by-user' || 'cancelled-popup-request' => null,
    'invalid-credential' || 'wrong-password' || 'user-not-found' => 'E-posta veya şifre hatalı',
    'email-already-in-use' => 'Bu e-postayla bir hesap var, giriş yapmayı dene',
    'invalid-email' => 'Geçerli bir e-posta yaz',
    'weak-password' => 'Daha güçlü bir şifre seç',
    'too-many-requests' => 'Çok fazla deneme yapıldı, biraz sonra tekrar dene',
    'network-request-failed' => 'İnternet bağlantını kontrol et',
    _ => 'Bir hata oluştu (${e.code})',
  };
}

/// Email + password or Google, whichever the user prefers.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(), email = TextEditingController(), password = TextEditingController();
  bool isNew = false, busy = false;

  FirebaseAuth get auth => FirebaseAuth.instance;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void _show(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => busy = true);
    try {
      await action();
    } catch (e) {
      final text = authErrorText(e);
      if (text != null) _show(text);
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> _submit() async {
    if (!form.currentState!.validate()) return;
    // Read first: creating the account replaces this screen and disposes the controllers.
    final n = name.text.trim(), e = email.text.trim(), p = password.text;
    await _run(() async {
      if (!isNew) {
        await auth.signInWithEmailAndPassword(email: e, password: p);
        return;
      }
      final user = (await auth.createUserWithEmailAndPassword(email: e, password: p)).user!;
      await user.updateDisplayName(n);
      await user.sendEmailVerification();
    });
  }

  Future<void> _google() => _run(() async {
        if (kIsWeb) {
          await auth.signInWithPopup(GoogleAuthProvider());
          return;
        }
        final account = await GoogleSignIn.instance.authenticate();
        await auth.signInWithCredential(GoogleAuthProvider.credential(idToken: account.authentication.idToken));
      });

  Future<void> _resetPassword() async {
    if (email.text.trim().isEmpty) return _show('Önce e-postanı yaz');
    await _run(() async {
      await auth.sendPasswordResetEmail(email: email.text.trim());
      _show('Bu e-postayla bir hesap varsa sıfırlama bağlantısı gönderildi');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Form(
              key: form,
              child: AutofillGroup(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Container(height: 8, color: swissRed),
                  const SizedBox(height: 16),
                  Text('Bölüşelim.', style: Theme.of(context).textTheme.displaySmall),
                  const SizedBox(height: 8),
                  Text('Aynı yolu gidenler, masrafı bölüşür.', style: Theme.of(context).textTheme.bodyLarge),
                  const SizedBox(height: 40),
                  OutlinedButton(onPressed: busy ? null : _google, child: const Text('Google ile devam et')),
                  const Padding(padding: EdgeInsets.all(12), child: Text('veya', textAlign: TextAlign.center)),
                  if (isNew)
                    TextFormField(
                      controller: name,
                      maxLength: 60,
                      autofillHints: const [AutofillHints.name],
                      decoration: const InputDecoration(labelText: 'Adın'),
                      validator: (v) => v!.trim().isEmpty ? 'Adını yaz' : null,
                    ),
                  TextFormField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(labelText: 'E-posta'),
                    validator: (v) => v!.contains('@') ? null : 'Geçerli bir e-posta yaz',
                  ),
                  TextFormField(
                    controller: password,
                    obscureText: true,
                    autofillHints: [isNew ? AutofillHints.newPassword : AutofillHints.password],
                    decoration: const InputDecoration(labelText: 'Şifre'),
                    onFieldSubmitted: (_) => busy ? null : _submit(),
                    validator: (v) => isNew && v!.length < 8 ? 'En az 8 karakter' : null,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(onPressed: busy ? null : _submit, child: Text(isNew ? 'Kayıt ol' : 'Giriş yap')),
                  TextButton(
                    onPressed: busy ? null : () => setState(() => isNew = !isNew),
                    child: Text(isNew ? 'Hesabım var' : 'Yeni hesap oluştur'),
                  ),
                  if (!isNew)
                    TextButton(onPressed: busy ? null : _resetPassword, child: const Text('Şifremi unuttum')),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
