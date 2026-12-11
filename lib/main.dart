
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/login_screen.dart';
import 'theme.dart';

void main() {
  runApp(const SimahfalApp());
}

class SimahfalApp extends StatelessWidget {
  const SimahfalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SIMAHFAL',
      debugShowCheckedModeBanner: false,
      theme: temaSimahfal(),
      locale: const Locale('id'),
      supportedLocales: const [Locale('id')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const LoginScreen(),
    );
  }
}
