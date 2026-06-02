import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dart:io';
import '../../../config/constants.dart';
import 'profile_setup_screen.dart';
import '../settings/settings_screen.dart';
import '../../../services/repository_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final RepositoryService _repo = RepositoryService();
  Map<String, dynamic>? _profileData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final data = await _repo.getUserProfile();
    if (mounted) {
      setState(() {
        _profileData = data;
        _isLoading = false;
      });
    }
  }

  ImageProvider _getImage(String? photoUrl) {
    if (photoUrl != null && photoUrl.isNotEmpty) {
      File imgFile = File(photoUrl);
      if (imgFile.existsSync()) {
        return FileImage(imgFile);
      }
      if (photoUrl.startsWith('http')) {
        return NetworkImage(photoUrl);
      }
    }
    return const AssetImage("assets/images/default_avatar.png");
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator(color: kTuruncuColor)),
      );
    }

    final data = _profileData ?? {};
    final String name = data['name'] ?? "Foydalanuvchi";
    final String email = data['email'] ?? "Tezkor kirish";
    final String school = data['school'] ?? "-";
    final String region = (data['region'] ?? "").toString().tr();
    final String gender = (data['gender'] ?? "").toString().tr();
    final String height = "${data['height'] ?? 0} sm";
    final String weight = "${data['weight'] ?? 0} kg";

    String birthDate = "-";
    if (data['birthDate'] != null) {
      birthDate = DateFormat('dd.MM.yyyy').format(DateTime.fromMillisecondsSinceEpoch(data['birthDate']));
    }

    final String? photoUrl = data['photoUrl'];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("profile_setup_title".tr()),
        backgroundColor: kTuruncuColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold
        ),
        actions: [
          IconButton(
            onPressed: () async {
              await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen())
              );
              _loadProfile();
            },
            icon: const Icon(Icons.settings),
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 80,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: kTuruncuColor,
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
                  ),
                ),
                Positioned(
                  top: 20,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)
                        ]
                    ),
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.grey[200],
                      backgroundImage: _getImage(photoUrl),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 70),

            Text(
              name,
              style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black
              ),
            ),
            const SizedBox(height: 5),
            Text(
              email,
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),

            const SizedBox(height: 10),

            ElevatedButton.icon(
              onPressed: () async {
                await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfileSetupScreen())
                );
                _loadProfile();
              },
              icon: const Icon(Icons.edit, size: 18),
              label: const Text("Tahrirlash"),
              style: ElevatedButton.styleFrom(
                  backgroundColor: kTuruncuColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10)
              ),
            ),

            const SizedBox(height: 20),

            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 5))
                  ]
              ),
              child: Column(
                children: [
                  _buildProfileItem(Icons.location_city, "profile_school_label".tr(), school),
                  const Divider(indent: 50, endIndent: 20, height: 1),
                  _buildProfileItem(Icons.map, "profile_region_label".tr(), region),
                  const Divider(indent: 50, endIndent: 20, height: 1),
                  _buildProfileItem(Icons.people, "profile_gender_label".tr(), gender),
                  const Divider(indent: 50, endIndent: 20, height: 1),
                  _buildProfileItem(Icons.calendar_today, "profile_birth_label".tr(), birthDate),
                  const Divider(indent: 50, endIndent: 20, height: 1),
                  _buildProfileItem(Icons.height, "profile_height_label".tr(), height),
                  const Divider(indent: 50, endIndent: 20, height: 1),
                  _buildProfileItem(Icons.monitor_weight, "profile_weight_label".tr(), weight),
                ],
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: kTuruncuColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: kTuruncuColor, size: 22),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 12,
                      fontWeight: FontWeight.w500
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.w600
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}