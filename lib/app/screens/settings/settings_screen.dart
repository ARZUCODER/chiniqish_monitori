import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dart:io';
import '../../../config/constants.dart';
import '../../../services/repository_service.dart';
import '../../screens/profile/profile_setup_screen.dart';
import '../../screens/intro/onboarding_screen.dart';
import 'help_support_screen.dart';
import '../../../landing_page/privacy_screen.dart';
import '../../../landing_page/terms_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final RepositoryService _repo = RepositoryService();
  String _userName = "Foydalanuvchi";
  String _email = "";
  String? _photoUrl;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final profile = await _repo.getUserProfile();
    if(profile != null) {
      setState(() {
        _userName = profile['name'] ?? "Foydalanuvchi";
        _email = profile['email'] ?? "Lokal hisob";
        _photoUrl = profile['photoUrl'];
      });
    }
  }

  void _changeLanguage() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: const Text("O'zbekcha"), onTap: () { context.setLocale(const Locale('uz')); Navigator.pop(context); }),
            ListTile(title: const Text("Русский"), onTap: () { context.setLocale(const Locale('ru')); Navigator.pop(context); }),
            ListTile(title: const Text("English"), onTap: () { context.setLocale(const Locale('en')); Navigator.pop(context); }),
          ],
        );
      },
    );
  }

  // Hisobni o'chirish (To'liq tozalash)
  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("landing_delete_account".tr(), style: const TextStyle(color: Colors.red)),
        content: const Text("Barcha ma'lumotlaringiz (natijalar, tarix) o'chirib yuboriladi. Davom etasizmi?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("YO'Q")),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await _repo.clearAllData();
              if (mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const OnboardingScreen()),
                      (route) => false,
                );
              }
            },
            child: const Text("HA, O'CHIRILSIN", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  // Chiqish (Faqat bosh sahifaga qaytish, ma'lumot o'chmaydi)
  void _logout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Tizimdan chiqish"),
        content: const Text("Haqiqatan ham chiqmoqchimisiz? Ma'lumotlaringiz qurilmada saqlanib qoladi."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("YO'Q")),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              // Onboardingga qaytarish
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const OnboardingScreen()),
                    (route) => false,
              );
            },
            child: const Text("HA", style: TextStyle(color: kTuruncuColor, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  ImageProvider _getAvatar() {
    if (_photoUrl != null && _photoUrl!.isNotEmpty) {
      File imgFile = File(_photoUrl!);
      if (imgFile.existsSync()) return FileImage(imgFile);
    }
    return const AssetImage("assets/images/default_avatar.png");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kTuruncuColor,
      appBar: AppBar(
        title: const Text("SOZLAMALAR"),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        margin: const EdgeInsets.only(top: 10),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: kTuruncuColor,
                    backgroundImage: _getAvatar(),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _userName,
                          style: const TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          _email,
                          style: const TextStyle(color: Colors.grey),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 20),
            _buildTile(
              icon: Icons.edit,
              title: "profile_setup_title".tr(),
              onTap: () async {
                await Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileSetupScreen()));
                _loadUser();
              },
            ),
            _buildTile(
              icon: Icons.help_outline,
              title: "Yordam",
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpSupportScreen())),
            ),
            _buildTile(
              icon: Icons.language,
              title: "Tilni o'zgartirish",
              subtitle: context.locale.languageCode.toUpperCase(),
              onTap: _changeLanguage,
            ),
            _buildTile(
              icon: Icons.privacy_tip,
              title: "privacy_policy".tr(),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyScreen())),
            ),
            _buildTile(
              icon: Icons.description,
              title: "terms_conditions".tr(),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TermsScreen())),
            ),
            const Divider(),

            // CHIQISH TUGMASI (YANGI)
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.black87),
              title: const Text("Chiqish", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600)),
              onTap: _logout,
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            ),

            // HISOBNI O'CHIRISH
            ListTile(
              leading: const Icon(Icons.delete_forever, color: Colors.red),
              title: Text("landing_delete_account".tr(), style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w900)),
              onTap: _confirmDelete,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTile({required IconData icon, required String title, String? subtitle, VoidCallback? onTap}) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey[700]),
      title: Text(title, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w600)),
      subtitle: subtitle != null ? Text(subtitle, style: const TextStyle(color: Colors.grey)) : null,
      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: onTap,
    );
  }
}