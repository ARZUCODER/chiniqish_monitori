import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../config/constants.dart';
import '../../../services/prefs_service.dart';
import '../profile/profile_setup_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> _pages = [
    {
      "title": "JISMONIY TAYYORGARLIK",
      "desc": "Ilmiy yondashuv asosida bosqichli mashg'ulotlar dasturi.",
      "image": "assets/images/onboarding_1.png",
    },
    {
      "title": "ANIQ STATISTIKA",
      "desc": "Chiniqish indeksi orqali jismoniy holatini muntazam monitoring qilish.",
      "image": "assets/images/onboarding_2.png",
    },
    {
      "title": "SHAXSIY YUKSALISH",
      "desc": "Jismoniy tayyorgarlik darajalarini maqsadli rivojlantirish.",
      "image": "assets/images/onboarding_3.png",
    },
  ];

  void _finishOnboarding() async {
    await PrefsService.setNotFirstTime();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ProfileSetupScreen(isFirstTime: true)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _finishOnboarding,
            child: const Text("O'TKAZIB YUBORISH", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
          )
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            height: 250,
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(color: kTuruncuColor.withOpacity(0.2), blurRadius: 40, spreadRadius: 5)
                              ],
                              border: Border.all(color: kTuruncuColor.withOpacity(0.3), width: 1),
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                _pages[index]['image'],
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(Icons.image_not_supported, size: 80, color: kTuruncuColor);
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),
                          Text(
                              _pages[index]['title'],
                              style: kHeadStyle.copyWith(color: kTuruncuColor),
                              textAlign: TextAlign.center
                          ),
                          const SizedBox(height: 15),
                          Text(
                              _pages[index]['desc'],
                              style: const TextStyle(fontSize: 16, color: Colors.grey, height: 1.5),
                              textAlign: TextAlign.center
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                    (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  height: 8,
                  width: _currentPage == index ? 25 : 8,
                  decoration: BoxDecoration(
                    color: _currentPage == index ? kTuruncuColor : Colors.grey[300],
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(30),
              child: SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    if (_currentPage == _pages.length - 1) {
                      _finishOnboarding();
                    } else {
                      _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeIn);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kTuruncuColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 10,
                  ),
                  child: Text(
                    _currentPage == _pages.length - 1 ? "BOSHLASH" : "general_continue".tr(),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}