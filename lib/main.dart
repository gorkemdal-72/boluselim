import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'screens/my_rides.dart';
import 'screens/my_trips.dart';
import 'screens/search.dart';
import 'screens/sign_in.dart';
import 'screens/verify_email.dart';
import 'store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final app = await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (app.options.projectId.startsWith('demo-')) {
    await FirebaseAuth.instance.useAuthEmulator('localhost', 9099);
    FirebaseFirestore.instance.useFirestoreEmulator('localhost', 18085);
  } else if (!kIsWeb) {
    await GoogleSignIn.instance.initialize();
  }
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.userChanges(),
      builder: (context, snapshot) {
        final user = snapshot.data;
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _app(const Scaffold(body: Center(child: CircularProgressIndicator())));
        }
        if (user == null) return _app(const SignInScreen());
        if (!user.emailVerified) return _app(const VerifyEmailScreen());
        // Above MaterialApp so pushed screens see the store too.
        return ChangeNotifierProvider(
          key: ValueKey(user.uid),
          create: (_) => AppStore(uid: user.uid, name: user.displayName ?? 'İsimsiz'),
          child: _app(const HomeScreen()),
        );
      },
    );
  }

  Widget _app(Widget home) => MaterialApp(
        title: 'Bölüşelim',
        debugShowCheckedModeBanner: false,
        theme: swissTheme,
        home: home,
      );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    return Scaffold(
      appBar: AppBar(title: const Text('Bölüşelim'), actions: [
        IconButton(tooltip: 'Çıkış yap', icon: const Icon(Icons.logout), onPressed: FirebaseAuth.instance.signOut),
      ]),
      body: Column(children: [
        if (store.error != null)
          MaterialBanner(
            content: Text(store.error!),
            actions: [TextButton(onPressed: store.clearError, child: const Text('Tamam'))],
          ),
        Expanded(child: const [SearchScreen(), MyRidesScreen(), MyTripsScreen()][tab]),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.search), label: 'Yolculuk Bul'),
          NavigationDestination(icon: Icon(Icons.directions_car), label: 'Güzergahlarım'),
          NavigationDestination(icon: Icon(Icons.event_seat), label: 'Katıldıklarım'),
        ],
      ),
    );
  }
}
