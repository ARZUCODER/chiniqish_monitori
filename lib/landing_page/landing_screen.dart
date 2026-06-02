import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../config/constants.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _changeLanguage(String code) {
    context.setLocale(Locale(code));
  }

  Future<void> _launchPlayStore() async {
    final Uri playStoreUrl = Uri.parse('https://play.google.com/store/apps/details?id=com.arzucoder.chiniqish_monitori');
    if (await canLaunchUrl(playStoreUrl)) {
      await launchUrl(playStoreUrl, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Havolani ochib bo'lmadi")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('assets/icon/app_logo.png', height: 30),
            const SizedBox(width: 10),
            const Text("SAN.GAY-1", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black)),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        actions: [
          TextButton(onPressed: () => _changeLanguage('uz'), child: const Text("UZ")),
          TextButton(onPressed: () => _changeLanguage('ru'), child: const Text("RU")),
          TextButton(onPressed: () => _changeLanguage('en'), child: const Text("EN")),
          const SizedBox(width: 20),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 20),
              decoration: const BoxDecoration(gradient: kMainBackgroundGradient),
              child: Column(
                children: [
                  Text("landing_title".tr(), style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: Colors.white), textAlign: TextAlign.center),
                  const SizedBox(height: 20),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 700),
                    child: Text("landing_subtitle".tr(), style: const TextStyle(fontSize: 18, color: Colors.white), textAlign: TextAlign.center),
                  ),
                  const SizedBox(height: 40),
                  Wrap(
                    spacing: 20,
                    runSpacing: 20,
                    alignment: WrapAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _launchPlayStore,
                        icon: const Icon(Icons.android),
                        label: Text("landing_download".tr()),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
                          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                      if (kIsWeb)
                        ScaleTransition(
                          scale: _scaleAnimation,
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.pushNamed(context, '/demo_app'),
                            icon: const Icon(Icons.play_arrow, color: kTuruncuColor),
                            label: const Text("DEMO VERSIYA", style: TextStyle(color: kTuruncuColor)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
                              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              color: Colors.grey[100],
              padding: const EdgeInsets.all(40),
              width: double.infinity,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(onPressed: () => Navigator.pushNamed(context, '/privacy'), child: Text("privacy_policy".tr())),
                      const SizedBox(width: 20),
                      TextButton(onPressed: () => Navigator.pushNamed(context, '/terms'), child: Text("terms_conditions".tr())),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text("landing_copyright".tr(), style: const TextStyle(color: Colors.grey)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}