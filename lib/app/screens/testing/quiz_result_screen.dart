import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../config/constants.dart';

class QuizResultScreen extends StatelessWidget {
  final Map<String, dynamic> data;
  const QuizResultScreen({super.key, required this.data});

  String _formatTime(int seconds) {
    int min = seconds ~/ 60;
    int sec = seconds % 60;
    return "$min ${'quiz_min'.tr()} $sec sek";
  }

  @override
  Widget build(BuildContext context) {
    final int correct = data['total_correct'];
    final int total = data['total_questions'];
    // 1.1 ga ko'paytirish (yangi talab)
    final double finalScore = correct * 1.1;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.emoji_events, size: 80, color: kTuruncuColor),
              const SizedBox(height: 20),

              // BALL KORSATISH
              Text("UMUMIY BALL", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)),
              Text(
                finalScore.toStringAsFixed(1), // 12.1 kabi formatda
                style: const TextStyle(fontSize: 60, fontWeight: FontWeight.w900, color: kTuruncuColor),
              ),

              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10)),
                child: Text(
                  "To'g'ri javoblar: $correct / $total",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),

              const SizedBox(height: 30),
              Text("${'quiz_time_taken'.tr()} ${_formatTime(data['time_seconds'])}", style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 20),

              _buildStatRow("quiz_subject_ona_tili".tr(), data['ona_tili'], 10, Colors.purple),
              _buildStatRow("quiz_subject_matem".tr(), data['matem'], 10, Colors.blue),
              _buildStatRow("quiz_subject_tarix".tr(), data['tarix'], 10, Colors.orange),

              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kTuruncuColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: Text("general_continue".tr(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow(String title, int score, int total, Color color) {
    double progress = score / total;
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text("$score / $total", style: TextStyle(fontWeight: FontWeight.bold, color: color)),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: color.withOpacity(0.1),
            color: color,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          )
        ],
      ),
    );
  }
}