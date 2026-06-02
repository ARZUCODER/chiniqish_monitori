import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_web_plugins/flutter_web_plugins.dart'; // <-- MUHIM: URLni tozalash uchun
import 'config/app_theme.dart';
import 'landing_page/landing_screen.dart';
import 'landing_page/privacy_screen.dart';
import 'landing_page/terms_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // URLdagi # belgisini olib tashlash (sangay.web.app/#/privacy emas, sangay.web.app/privacy bo'lishi uchun)
  usePathUrlStrategy();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await EasyLocalization.ensureInitialized();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('uz'), Locale('ru'), Locale('en')],
      path: 'assets/translations',
      fallbackLocale: const Locale('uz'),
      startLocale: const Locale('uz'),
      child: const LandingApp(),
    ),
  );
}

class LandingApp extends StatelessWidget {
  const LandingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SAN.GAY-1',
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: AppTheme.orangeTheme,

      // Boshlang'ich sahifa
      initialRoute: '/',

      // Marshrutlar (Siz xohlagan ssilkalar)
      routes: {
        // Bosh sahifa
        '/': (context) => const LandingScreen(),

        // Hisobni o'chirish (Landing page ichida forma borligi uchun shu yerga yo'naltiramiz)
        '/delete-account': (context) => const LandingScreen(),

        // Maxfiylik siyosati
        '/privacy': (context) => const PrivacyScreen(),

        // Foydalanish shartlari
        '/terms': (context) => const TermsScreen(),
      },
    );
  }
}