import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dart:io';
import '../../../config/constants.dart';
import '../../widgets/premium_card.dart';
import '../../../services/repository_service.dart';
import '../profile/profile_screen.dart';
import '../monitoring/heart_rate_monitor_screen.dart';
import '../monitoring/lung_capacity_screen.dart';
import '../monitoring/endurance_run_screen.dart';
import '../monitoring/interval_run_screen.dart';
import '../monitoring/mat_test_screen.dart';
import '../monitoring/breath_holding_screen.dart';
import '../monitoring/fatigue_test_screen.dart';
import '../training/plan_details_screen.dart';
import '../training/video_course_screen.dart';
import '../analysis/video_analysis_screen.dart';
import '../analysis/ai_nutrition_screen.dart';
import '../testing/academic_quiz_screen.dart';
import '../results/result_analysis_screen.dart';
import '../results/university_admission_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final RepositoryService _repo = RepositoryService();
  String _userName = "Sportchi";
  String? _photoUrl;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final data = await _repo.getUserProfile();
    if (data != null) {
      if (mounted) {
        setState(() {
          _userName = data['name'] ?? "Sportchi";
          _photoUrl = data['photoUrl'];
        });
      }
    }
  }

  ImageProvider _getAvatar() {
    if (_photoUrl != null && _photoUrl!.isNotEmpty) {
      File imgFile = File(_photoUrl!);
      if (imgFile.existsSync()) return FileImage(imgFile);
      if (_photoUrl!.startsWith('http')) return NetworkImage(_photoUrl!);
    }
    return const AssetImage("assets/images/default_avatar.png");
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> menuItems = [
      {
        "title": "menu_heart_rate".tr(),
        "desc": "",
        "image": "assets/images/monitoring_check.png",
        "icon": Icons.favorite_border,
        "screen": const HeartRateMonitorScreen(),
      },
      {
        "title": "menu_lung_capacity".tr(),
        "desc": "",
        "image": "assets/images/lung_capacity.png",
        "icon": Icons.timer,
        "screen": const LungCapacityScreen(),
      },
      {
        "title": "menu_endurance".tr(),
        "desc": "",
        "image": "assets/images/endurance_run.png",
        "icon": Icons.timer,
        "screen": const EnduranceRunScreen(),
      },
      {
        "title": "menu_rsa".tr(),
        "desc": "",
        "image": "assets/images/rsa_testi.png",
        "icon": Icons.flash_on,
        "screen": const IntervalRunScreen(),
      },
      {
        "title": "Maxsus Amaliy Test ",
        "desc": "",
        "image": "assets/images/mat_test.png",
        "icon": Icons.show_chart,
        "screen": const MatTestScreen(),
      },
      {
        "title": "menu_stange".tr(),
        "desc": "",
        "image": "assets/images/breath_holding.png",
        "icon": Icons.pool,
        "screen": const BreathHoldingScreen(),
      },
      {
        "title": "menu_plan_4".tr(),
        "desc": "",
        "image": "assets/images/workout_plan_4.png",
        "icon": Icons.calendar_view_month,
        "screen": const PlanDetailsScreen(title: "4 Oylik Boshlang'ich", planId: "plan_4_month"),
      },
      {
        "title": "menu_plan_3".tr(),
        "desc": "",
        "image": "assets/images/workout_plan_3.png",
        "icon": Icons.calendar_today,
        "screen": const PlanDetailsScreen(title: "3 Oylik Maxsus", planId: "plan_3_month"),
      },
      {
        "title": "menu_plan_2".tr(),
        "desc": "",
        "image": "assets/images/workout_plan_2.png",
        "icon": Icons.date_range,
        "screen": const PlanDetailsScreen(title: "2 Oylik Yakuniy", planId: "plan_2_month"),
      },
      {
        "title": "menu_sanjay_10".tr(),
        "desc": "",
        "image": "assets/images/sanjay_10.png",
        "icon": Icons.loop,
        "screen": const VideoCourseScreen(title: "SAN.GAY-1", category: "sanjay_10"),
      },
      {
        "title": "menu_sanjay_21".tr(),
        "desc": "",
        "image": "assets/images/sanjay_10.png",
        "icon": Icons.fitness_center,
        "screen": const VideoCourseScreen(title: "SAN.GAY-1", category: "sanjay_21"),
      },
      {
        "title": "menu_smartform".tr(),
        "desc": "",
        "image": "assets/images/video_analysis.png",
        "icon": Icons.video_camera_front,
        "screen": const VideoAnalysisScreen(),
      },
      {
        "title": "menu_fatigue".tr(),
        "desc": "",
        "image": "assets/images/fatigue_test.png",
        "icon": Icons.warning_amber_rounded,
        "screen": const FatigueTestScreen(),
      },
      {
        "title": "menu_quiz".tr(),
        "desc": "",
        "image": "assets/images/academic_quiz.png",
        "icon": Icons.quiz,
        "screen": const AcademicQuizScreen(),
      },
      {
        "title": "menu_results".tr(),
        "desc": "",
        "image": "assets/images/result_analysis.png",
        "icon": Icons.calculate,
        "screen": const ResultAnalysisScreen(),
      },
      {
        "title": "menu_university".tr(),
        "desc": "",
        "image": "assets/images/university.png",
        "icon": Icons.school,
        "screen": const UniversityAdmissionScreen(),
      },
      {
        "title": "menu_nutrition".tr(),
        "desc": "",
        "image": "assets/images/ai_food.png",
        "icon": Icons.restaurant_menu,
        "screen": const AiNutritionScreen(),
      },
    ];

    return Scaffold(
      backgroundColor: kTuruncuColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 25),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("dashboard_title".tr(), style: kHeadStyle),
                        const SizedBox(height: 5),
                        Text(
                          "${'dashboard_hello'.tr()}, $_userName 👋",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () async {
                      await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ProfileScreen())
                      );
                      _loadUser();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)
                          ]
                      ),
                      child: CircleAvatar(
                        radius: 26,
                        backgroundColor: Colors.grey[200],
                        backgroundImage: _getAvatar(),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.only(top: 25, left: 16, right: 16),
                decoration: const BoxDecoration(
                  color: Color(0xFFFAFAFA),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: menuItems.length,
                  padding: const EdgeInsets.only(bottom: 20),
                  itemBuilder: (context, index) {
                    final item = menuItems[index];
                    return PremiumCard(
                      title: item['title'],
                      subtitle: item['desc'],
                      imagePath: item['image'],
                      icon: item['icon'],
                      btnText: "general_continue".tr(),
                      onTap: () {
                        if (item['screen'] != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => item['screen']),
                          );
                        }
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
