import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../config/constants.dart';
import '../../../services/ai_service.dart';

class AiNutritionScreen extends StatefulWidget {
  const AiNutritionScreen({super.key});

  @override
  State<AiNutritionScreen> createState() => _AiNutritionScreenState();
}

class _AiNutritionScreenState extends State<AiNutritionScreen> {
  File? _image;
  final ImagePicker _picker = ImagePicker();
  final AiService _aiService = AiService();

  bool _isAnalyzing = false;
  String? _result;

  Future<void> _pickAndAnalyze(ImageSource source) async {
    final XFile? picked = await _picker.pickImage(
      source: source,
      imageQuality: 50,
    );

    if (picked != null) {
      setState(() {
        _image = File(picked.path);
        _result = null;
        _isAnalyzing = true;
      });

      String result = await _aiService.analyzeFood(_image!);

      setState(() {
        _isAnalyzing = false;
        _result = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: kMainBackgroundGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text("menu_nutrition".tr()),
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
          titleTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 30),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.all(20),
                width: double.infinity,
                height: 300,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
                  image: _image != null ? DecorationImage(image: FileImage(_image!), fit: BoxFit.cover) : null,
                ),
                child: _image == null
                    ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.add_a_photo, size: 60, color: Colors.grey),
                    SizedBox(height: 10),
                    Text("Taomni rasmga oling", style: TextStyle(color: Colors.grey, fontSize: 16)),
                  ],
                )
                    : null,
              ),

              if (_isAnalyzing)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Column(
                    children: [
                      CircularProgressIndicator(color: Colors.white),
                      SizedBox(height: 10),
                      Text("Gemini AI Tahlil qilmoqda...", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),

              if (_result != null && !_isAnalyzing)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(20),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.auto_awesome, color: kOrangeDark),
                          SizedBox(width: 10),
                          Text("GEMINI XULOSASI", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: kOrangeDark)),
                        ],
                      ),
                      const Divider(color: kOrangeDark),
                      MarkdownBody(
                        data: _result!,
                        styleSheet: MarkdownStyleSheet(
                          p: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87),
                          strong: const TextStyle(fontWeight: FontWeight.bold, color: kOrangeDark),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _pickAndAnalyze(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt, color: Colors.white),
                        label: const Text("KAMERA", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(backgroundColor: kOrangeDark, padding: const EdgeInsets.symmetric(vertical: 15)),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _pickAndAnalyze(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library, color: kOrangeDark),
                        label: const Text("GALEREYA", style: TextStyle(color: kOrangeDark, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: kOrangeDark),
                            padding: const EdgeInsets.symmetric(vertical: 15)
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}