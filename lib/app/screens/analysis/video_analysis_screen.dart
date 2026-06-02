import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:video_compress/video_compress.dart';
import 'dart:io';
import '../../../config/constants.dart';
import '../../../services/ai_service.dart';
import '../../../services/repository_service.dart';

class VideoAnalysisScreen extends StatefulWidget {
  const VideoAnalysisScreen({super.key});

  @override
  State<VideoAnalysisScreen> createState() => _VideoAnalysisScreenState();
}

class _VideoAnalysisScreenState extends State<VideoAnalysisScreen> {
  final ImagePicker _picker = ImagePicker();
  final AiService _aiService = AiService();
  final RepositoryService _repo = RepositoryService();

  bool _isProcessing = false;
  String _statusText = "";
  String? _aiResult;

  @override
  void dispose() {
    VideoCompress.deleteAllCache();
    super.dispose();
  }

  Future<void> _pickAndAnalyzeVideo(ImageSource source) async {
    try {
      final XFile? video = await _picker.pickVideo(
        source: source,
        maxDuration: const Duration(minutes: 2),
      );

      if (video == null) return;

      setState(() {
        _isProcessing = true;
        _aiResult = null;
        _statusText = "Video hajmi kichraytirilmoqda...";
      });

      final MediaInfo? mediaInfo = await VideoCompress.compressVideo(
        video.path,
        quality: VideoQuality.MediumQuality,
        deleteOrigin: false,
      );

      if (mediaInfo == null || mediaInfo.file == null) {
        throw Exception("Videoni siqishda xatolik yuz berdi");
      }

      File compressedFile = mediaInfo.file!;

      setState(() {
        _statusText = "AI tahlil qilmoqda (Gemini)...";
      });

      String aiResult = await _aiService.analyzeVideo(compressedFile);

      await _repo.saveMeasurement('video_analysis', {
        'videoPath': video.path,
        'aiResult': aiResult,
        'formattedDate': DateFormat('dd.MM.yyyy HH:mm').format(DateTime.now()),
      });

      setState(() {
        _aiResult = aiResult;
        _isProcessing = false;
      });

    } catch (e) {
      setState(() {
        _isProcessing = false;
        _aiResult = "Xatolik yuz berdi: $e";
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
          title: Text("menu_smartform".tr()),
          iconTheme: const IconThemeData(color: Colors.white),
          titleTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 30),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]
                ),
                child: Column(
                  children: [
                    const Icon(Icons.video_camera_front, size: 60, color: kOrangeDark),
                    const SizedBox(height: 10),
                    Text(
                      "Mashq videosini yuklang.\nVideo hajmi kichraytiriladi va AI tahlil qiladi.",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 20),

                    if (_isProcessing) ...[
                      const CircularProgressIndicator(color: kOrangeDark),
                      const SizedBox(height: 15),
                      Text(
                          _statusText,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.bold, color: kOrangeDark)
                      ),
                    ] else ...[
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _pickAndAnalyzeVideo(ImageSource.camera),
                              icon: const Icon(Icons.videocam, color: Colors.white),
                              label: const Text("KAMERA", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: kOrangeDark,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _pickAndAnalyzeVideo(ImageSource.gallery),
                              icon: const Icon(Icons.upload_file, color: kOrangeDark),
                              label: const Text("GALEREYA", style: TextStyle(color: kOrangeDark, fontWeight: FontWeight.bold)),
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  side: const BorderSide(color: kOrangeDark),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                              ),
                            ),
                          ),
                        ],
                      )
                    ]
                  ],
                ),
              ),

              if (_aiResult != null && !_isProcessing)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.auto_awesome, color: kOrangeDark),
                          SizedBox(width: 10),
                          Text("AI XULOSASI", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
                        ],
                      ),
                      const Divider(color: kOrangeDark, thickness: 1.5),
                      const SizedBox(height: 10),
                      MarkdownBody(
                        data: _aiResult!,
                        styleSheet: MarkdownStyleSheet(
                          p: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87),
                          strong: const TextStyle(fontWeight: FontWeight.bold, color: kOrangeDark),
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