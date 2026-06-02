import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:google_fonts/google_fonts.dart'; // Fontlar uchun

// --- Konfiguratsiya va Servislar ---
import 'config/app_theme.dart';
import 'config/constants.dart';
import 'firebase_options.dart';
import 'services/prefs_service.dart';
import 'services/repository_service.dart';

// --- Ekranlar ---
import 'app/screens/home/dashboard_screen.dart';
import 'app/screens/intro/onboarding_screen.dart';
import 'app/screens/profile/profile_setup_screen.dart';
import 'landing_page/landing_screen.dart';
import 'landing_page/privacy_screen.dart';
import 'landing_page/terms_screen.dart';
import 'widgets/web_phone_frame.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy(); // Webda URLdagi # belgisini olib tashlash uchun

  // Firebase initsializatsiyasi
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Hive (Lokal baza) initsializatsiyasi
  await Hive.initFlutter();
  await Hive.openBox('app_settings');
  await Hive.openBox('users');
  await Hive.openBox('measurements');
  await Hive.openBox('quiz_history');
  await Hive.openBox('plans');

  // Til sozlamalari
  await EasyLocalization.ensureInitialized();

  // Mobil qurilmalarda faqat vertikal rejimni qulflash
  if (!kIsWeb) {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('uz'), Locale('ru'), Locale('en')],
      path: 'assets/translations',
      fallbackLocale: const Locale('uz'),
      startLocale: const Locale('uz'),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SAN.GAY-1',
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: AppTheme.orangeTheme, // Ilova mavzusi (Olovrang)

      // Ilova ochilganda birinchi bo'lib SplashScreen chiqadi
      home: const SplashScreen(),

      routes: {
        '/demo_app': (context) => const WebPhoneFrame(
          child: DemoAppContainer(),
        ),
        '/privacy': (context) => const PrivacyScreen(),
        '/terms': (context) => const TermsScreen(),
      },
    );
  }
}

// ---------------------------------------------------------
// YANGI QO'SHILGAN SPLASH SCREEN KLASSI
// ---------------------------------------------------------
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();

    // Animatsiya sozlamalari (Logotip kattalashishi va paydo bo'lishi)
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _scale = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _controller.forward();

    // 3 soniyadan keyin asosiy tekshiruvga o'tish
    Timer(const Duration(seconds: 3), () {
      _navigateToNext();
    });
  }

  void _navigateToNext() {
    // Agar Web bo'lsa Landing Pagega, aks holda AuthWrapperga
    Widget nextScreen = kIsWeb ? const LandingScreen() : const AuthWrapper();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => nextScreen,
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 800),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: kMainBackgroundGradient, // constants.dart dagi olovrang gradient
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo Animatsiyasi
            ScaleTransition(
              scale: _scale,
              child: FadeTransition(
                opacity: _opacity,
                child: Container(
                  width: 140,
                  height: 140,
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      )
                    ],
                  ),
                  child: Image.asset(
                    // Rasmingiz joylashgan manzilni to'g'ri ko'rsating!
                    'assets/images/login_pic.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),

            // "XUSH KELIBSIZ" Yozuvi
            FadeTransition(
              opacity: _opacity,
              child: Column(
                children: [
                  Text(
                    "XUSH KELIBSIZ",
                    style: GoogleFonts.bebasNeue(
                        fontSize: 36,
                        color: Colors.white,
                        letterSpacing: 3,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.2),
                            offset: const Offset(0, 2),
                            blurRadius: 4,
                          )
                        ]
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "SAN.GAY-1",
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.9),
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 80),

            // Yuklanish indikatori (Pastda aylanib turadigan)
            const SizedBox(
              width: 30,
              height: 30,
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                strokeWidth: 3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// AUTH WRAPPER (Login holatini tekshiruvchi)
// ---------------------------------------------------------
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isLoading = true;
  bool _isFirstTime = true;
  bool _hasProfile = false;
  final RepositoryService _repo = RepositoryService();

  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  Future<void> _checkStatus() async {
    // 1. Ilova birinchi marta ochilyaptimi?
    final isFirst = await PrefsService.isFirstTime();
    // 2. Foydalanuvchi profili bormi?
    final hasProfile = await _repo.hasUserProfile();

    if (mounted) {
      setState(() {
        _isFirstTime = isFirst;
        _hasProfile = hasProfile;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Agar hali tekshiruv ketayotgan bo'lsa (Splash Screen buni yopadi, lekin ehtiyot shart)
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CircularProgressIndicator(color: kTuruncuColor),
        ),
      );
    }

    // 1. Yangi foydalanuvchi -> Onboarding (Tanishuv)
    if (_isFirstTime) {
      return const OnboardingScreen();
    }

    // 2. Profil yo'q bo'lsa -> Profil sozlash
    if (!_hasProfile) {
      return const ProfileSetupScreen(isFirstTime: true);
    }

    // 3. Hammasi joyida -> Asosiy menyu
    return const DashboardScreen();
  }
}

// Web Demo uchun konteyner (Faqat Webda ishlaydi)
class DemoAppContainer extends StatelessWidget {
  const DemoAppContainer({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.orangeTheme,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      home: const AuthWrapper(),
    );
  }
}