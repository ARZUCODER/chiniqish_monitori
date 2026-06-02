import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../config/constants.dart';

class WorkoutDetailScreen extends StatefulWidget {
  final Map<String, dynamic> data;
  const WorkoutDetailScreen({super.key, required this.data});

  @override
  State<WorkoutDetailScreen> createState() => _WorkoutDetailScreenState();
}

class _WorkoutDetailScreenState extends State<WorkoutDetailScreen> {
  YoutubePlayerController? _youtubeController;
  bool _isYoutubeVideo = false;

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  void _initVideo() {
    final String videoUrl = widget.data['videoUrl']?.toString() ?? "";

    if (videoUrl.isNotEmpty) {
      String? videoId = YoutubePlayer.convertUrlToId(videoUrl);
      if (videoId != null) {
        _isYoutubeVideo = true;
        _youtubeController = YoutubePlayerController(
          initialVideoId: videoId,
          flags: const YoutubePlayerFlags(
            autoPlay: true,
            mute: false,
            enableCaption: false,
            isLive: false,
            forceHD: false,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _youtubeController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 1-HOLAT: Agar video bor bo'lsa
    if (_isYoutubeVideo && _youtubeController != null) {
      return YoutubePlayerBuilder(
        player: YoutubePlayer(
          controller: _youtubeController!,
          showVideoProgressIndicator: true,
          progressIndicatorColor: kTuruncuColor,
          progressColors: const ProgressBarColors(
            playedColor: kTuruncuColor,
            handleColor: kTuruncuColor,
          ),
        ),
        builder: (context, player) {
          return Scaffold(
            backgroundColor: Colors.white,
            appBar: _buildAppBar(),
            body: Column(
              children: [
                // Video Player tepada
                player,
                // Matn qismi pastda
                Expanded(
                  child: _buildContent(),
                ),
              ],
            ),
          );
        },
      );
    }

    // 2-HOLAT: Video yo'q bo'lsa (Faqat matn chiqadi)
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: _buildContent(), // Player yo'q, darhol matn boshlanadi
      ),
    );
  }

  // AppBar hamma holatda bir xil bo'lishi uchun alohida funksiya
  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.black),
      title: const Text(
          "MASHQ",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)
      ),
      centerTitle: true,
    );
  }

  // Matnli kontent (Sarlavha, vaqt, tavsif, tugma)
  Widget _buildContent() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sarlavha
            Text(
              widget.data['title']?.toString().toUpperCase() ?? "",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.black),
            ),
            const SizedBox(height: 15),

            // Vaqt/Takrorlar ko'rsatkichi
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: kTuruncuColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.timer, size: 20, color: kTuruncuColor),
                  const SizedBox(width: 8),
                  Text(
                    widget.data['duration'] ?? "Vaqt belgilanmagan",
                    style: const TextStyle(color: kTuruncuColor, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
            Text("YO'RIQNOMA", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.grey[600])),
            const SizedBox(height: 10),

            // Asosiy matn
            Text(
              widget.data['description'] ?? "Ma'lumot yo'q",
              style: const TextStyle(fontSize: 16, height: 1.6, color: Colors.black87),
            ),

            const SizedBox(height: 40),

            // Tugatish tugmasi
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 5
                ),
                icon: const Icon(Icons.check_circle, color: Colors.white),
                // Agar tarjima faylida 'general_finish' bo'lmasa, oddiy tekst chiqadi
                label: Text("TUGATISH", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}