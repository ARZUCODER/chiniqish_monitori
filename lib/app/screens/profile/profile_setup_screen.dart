import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dart:io';
import '../../../config/constants.dart';
import '../home/dashboard_screen.dart';
import '../../../services/repository_service.dart';

class ProfileSetupScreen extends StatefulWidget {
  final bool isFirstTime;
  const ProfileSetupScreen({super.key, this.isFirstTime = false});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final RepositoryService _repo = RepositoryService();

  final _nameCtrl = TextEditingController();
  final _schoolCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();

  String _regionKey = "region_tashkent_city";
  String _genderKey = "gender_male";
  DateTime? _birthDate;
  File? _imageFile;
  String? _existingPhotoUrl; // Eski rasmni saqlash uchun
  bool _isLoading = false;

  final List<String> _regionKeys = [
    "region_tashkent_city", "region_tashkent_region", "region_andijan",
    "region_bukhara", "region_fergana", "region_jizzakh", "region_khorezm",
    "region_namangan", "region_navoiy", "region_kashkadarya",
    "region_karakalpakstan", "region_samarkand", "region_sirdarya",
    "region_surkhandarya"
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final data = await _repo.getUserProfile();
    if (data != null) {
      setState(() {
        _nameCtrl.text = data['name'] ?? "";
        _schoolCtrl.text = data['school'] ?? "";
        _heightCtrl.text = (data['height'] ?? "").toString();
        _weightCtrl.text = (data['weight'] ?? "").toString();
        _regionKey = data['region'] ?? _regionKeys[0];
        _genderKey = data['gender'] ?? "gender_male";
        if (data['birthDate'] != null) {
          _birthDate = DateTime.fromMillisecondsSinceEpoch(data['birthDate']);
        }
        // Eski rasmni yuklab olamiz
        _existingPhotoUrl = data['photoUrl'];
      });
    }
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _imageFile = File(picked.path);
      });
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(2008),
      firstDate: DateTime(1980),
      lastDate: DateTime.now(),
      locale: context.locale,
    );
    if (picked != null) {
      setState(() => _birthDate = picked);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    if (_birthDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("profile_birth_label".tr() + " tanlanmagan")));
      return;
    }

    setState(() => _isLoading = true);

    try {
      // RASM MANTIQI:
      // 1. Agar yangi rasm tanlangan bo'lsa (_imageFile), shuni olamiz.
      // 2. Agar yangisi bo'lmasa, eski saqlangan rasmni (_existingPhotoUrl) olamiz.
      String? photoPath = _imageFile?.path ?? _existingPhotoUrl;

      await _repo.saveUserProfile({
        'name': _nameCtrl.text.trim(),
        'email': 'Lokal Foydalanuvchi',
        'school': _schoolCtrl.text.trim(),
        'region': _regionKey,
        'gender': _genderKey,
        'height': double.tryParse(_heightCtrl.text) ?? 0,
        'weight': double.tryParse(_weightCtrl.text) ?? 0,
        'birthDate': _birthDate?.millisecondsSinceEpoch,
        'photoUrl': photoPath,
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      });

      if (mounted) {
        if (widget.isFirstTime) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const DashboardScreen()),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("general_save".tr()), backgroundColor: Colors.green),
          );
          Navigator.pop(context);
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("${'general_error'.tr()}: $e"), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  ImageProvider _getProfileImage() {
    // 1. Yangi tanlangan rasm
    if (_imageFile != null) return FileImage(_imageFile!);

    // 2. Bazadan kelgan eski rasm (agar fayl mavjud bo'lsa)
    if (_existingPhotoUrl != null && _existingPhotoUrl!.isNotEmpty) {
      File img = File(_existingPhotoUrl!);
      if (img.existsSync()) {
        return FileImage(img);
      }
    }

    // 3. Default avatar
    return const AssetImage("assets/images/default_avatar.png");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kTuruncuColor,
      appBar: AppBar(
        title: Text("profile_setup_title".tr()),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: kNeonHeaderStyle,
        automaticallyImplyLeading: !widget.isFirstTime,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        margin: const EdgeInsets.only(top: 10),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Center(
                  child: Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: kTuruncuColor, width: 3),
                        ),
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.grey[200],
                          backgroundImage: _getProfileImage(),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: kTuruncuColor,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                _buildInput("profile_name_label".tr(), _nameCtrl, Icons.person),
                const SizedBox(height: 16),
                _buildInput("profile_school_label".tr(), _schoolCtrl, Icons.location_city),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buildInput("profile_height_label".tr(), _heightCtrl, Icons.height, isNumber: true)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildInput("profile_weight_label".tr(), _weightCtrl, Icons.monitor_weight, isNumber: true)),
                  ],
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _regionKeys.contains(_regionKey) ? _regionKey : _regionKeys[0],
                  decoration: _inputDecor("profile_region_label".tr(), Icons.map),
                  dropdownColor: Colors.white,
                  isExpanded: true,
                  items: _regionKeys.map((key) => DropdownMenuItem(value: key, child: Text(key.tr(), overflow: TextOverflow.ellipsis))).toList(),
                  onChanged: (v) => setState(() => _regionKey = v!),
                ),
                const SizedBox(height: 16),

                // OVERFLOW MUAMMOSINI YECHISH UCHUN O'ZGARISH
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 4, // Jins qismi kichikroq
                      child: DropdownButtonFormField<String>(
                        value: _genderKey,
                        decoration: _inputDecor("profile_gender_label".tr(), Icons.people, compact: true),
                        dropdownColor: Colors.white,
                        isExpanded: true, // Matn sig'ishi uchun
                        items: ["gender_male", "gender_female"].map((key) => DropdownMenuItem(value: key, child: Text(key.tr(), overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14)))).toList(),
                        onChanged: (v) => setState(() => _genderKey = v!),
                      ),
                    ),
                    const SizedBox(width: 10), // Oraliq masofani kamaytirdim
                    Expanded(
                      flex: 5, // Sana qismi kattaroq
                      child: InkWell(
                        onTap: _selectDate,
                        child: InputDecorator(
                          decoration: _inputDecor("profile_birth_label".tr(), Icons.calendar_today, compact: true),
                          child: Text(
                            _birthDate == null ? "select_date".tr() : DateFormat('dd.MM.yyyy').format(_birthDate!),
                            style: const TextStyle(fontSize: 14),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveProfile,
                    style: ElevatedButton.styleFrom(backgroundColor: kTuruncuColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : Text("profile_btn_save".tr(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInput(String label, TextEditingController ctrl, IconData icon, {bool isNumber = false}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      validator: (v) => v!.isEmpty ? "general_error".tr() : null,
      decoration: _inputDecor(label, icon),
    );
  }

  // Compact parametri qo'shildi - ichki paddingni kamaytirish uchun
  InputDecoration _inputDecor(String label, IconData icon, {bool compact = false}) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(fontSize: 13), // Label shriftini kichraytirish
      prefixIcon: Icon(icon, color: kTuruncuColor, size: 20),
      prefixIconConstraints: const BoxConstraints(minWidth: 40), // Ikonka joyini optimallashtirish
      filled: true,
      fillColor: const Color(0xFFF9F9F9),
      contentPadding: compact
          ? const EdgeInsets.symmetric(horizontal: 10, vertical: 12)
          : const EdgeInsets.symmetric(horizontal: 15, vertical: 18),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    );
  }
}