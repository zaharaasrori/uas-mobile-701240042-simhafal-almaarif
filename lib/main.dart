
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'providers/santri_provider.dart';
import 'screens/login_screen.dart';
import 'services/notification_service.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi layanan notifikasi.
  await NotificationService.instance.init();

  runApp(const SimahfalApp());
}

class SimahfalApp extends StatelessWidget {
  const SimahfalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SantriProvider(),
      child: MaterialApp(
        title: 'SIMAHFAL Al-Ma\'arif',
        debugShowCheckedModeBanner: false,
        theme: temaSimahfal(),
        locale: const Locale('id'),
        supportedLocales: const [
          Locale('id'),
        ],
        localizationsDelegates:
        GlobalMaterialLocalizations.delegates,
        home: const LoginScreen(),
      ),
    );
  }
}
