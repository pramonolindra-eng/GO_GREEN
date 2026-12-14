import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/api/api.dart';
import 'core/storage/session_storage.dart';
import 'screens/splash_screen.dart';
import 'state/state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await PrefsSessionStorage.create();
  final api = GoGreenApi(ApiClient());

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppStore.seeded(
        api: api,
        storage: storage,
      ),
      child: const GoGreenApp(),
    ),
  );
}

class GoGreenApp extends StatelessWidget {
  const GoGreenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Go Green',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const SplashScreen(),
    );
  }
}
