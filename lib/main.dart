import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state/state.dart';
import 'theme.dart';
import 'screens/splash_screen.dart';

void main() => runApp(
      ChangeNotifierProvider(
        create: (_) => AppStore.seeded(),
        child: const GoGreenApp(),
      ),
    );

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
