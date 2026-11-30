import 'package:flutter/material.dart';
import 'screens/splash_page.dart';
import 'utils/app_theme.dart';

void main() => runApp(const PustakaKuApp());

class PustakaKuApp extends StatelessWidget {
  const PustakaKuApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'PustakaKu',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const SplashPage(),
      );
}
