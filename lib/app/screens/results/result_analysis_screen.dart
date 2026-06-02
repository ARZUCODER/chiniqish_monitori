import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../config/constants.dart';
import '../../../services/repository_service.dart';

class ResultAnalysisScreen extends StatefulWidget {
  const ResultAnalysisScreen({super.key});

  @override
  State<ResultAnalysisScreen> createState() => _ResultAnalysisScreenState();
}

class _ResultAnalysisScreenState extends State<ResultAnalysisScreen> {
  final RepositoryService _repo = RepositoryService();
  final _run100Controller = TextEditingController();
  final _run1kmController = TextEditingController();
  final _testScoreController = TextEditingController();
  double _totalScore = 0.0;
  bool _isLoading = false;

  void _calculateAndSave() async {
    if (_run100Controller.text.isEmpty || _run1kmController.text.isEmpty || _testScoreController.text.isEmpty) {
      _showError("Iltimos, barcha maydonlarni to'ldiring.");
      return;
    }

    setState(() => _isLoading = true);

    try {
      double run100 = double.tryParse(_run100Controller.text.replaceAll(',', '.')) ?? 0.0;
      double run1kmInput = double.tryParse(_run1kmController.text.replaceAll(',', '.')) ?? 0.0;
      double testScore = double.tryParse(_testScoreController.text.replaceAll(',', '.')) ?? 0.0;

      if (run100 < 10.0 || run100 > 25.0) {
        _showError("100 metrga yugurish vaqtini to'g'ri kiriting (10.0 dan 25.0 soniyagacha).");
        return;
      }

      int mins = run1kmInput.toInt();
      int secs = ((run1kmInput - mins) * 100).round();

      if (secs >= 60 || run1kmInput < 2.30 || run1kmInput > 8.00) {
        _showError("1000 metrga yugurish vaqti xato kiritildi. Soniya qismi 59 dan oshmasligi kerak (Masalan: 3.15). Ruxsat etilgan vaqt oralig'i: 2.30 - 8.00");
        return;
      }

      int totalSecs1km = (mins * 60) + secs;

      if (testScore < 0 || testScore > 33) {
        _showError("Test balli xato kiritildi. Iltimos, 0 dan 33 gacha bo'lgan raqam kiriting.");
        return;
      }

      double score100 = (15.5 - run100) * (78.0 / (15.5 - 11.5));
      if (score100 > 78.0) score100 = 78.0;
      if (score100 < 0.0) score100 = 0.0;

      double score1km = (240 - totalSecs1km) * (78.0 / (240 - 165));
      if (score1km > 78.0) score1km = 78.0;
      if (score1km < 0.0) score1km = 0.0;

      double total = score100 + score1km + testScore;

      final profile = await _repo.getUserProfile();
      if (profile != null) {
        profile['lastTotalScore'] = double.parse(total.toStringAsFixed(1));
        await _repo.saveUserProfile(profile);
      }

      await _repo.saveMeasurement('total_scores', {
        'run100': run100,
        'run1km': run1kmInput,
        'testScore': testScore,
        'totalScore': double.parse(total.toStringAsFixed(1)),
      });

      setState(() {
        _totalScore = total;
        _isLoading = false;
      });

      if (mounted) FocusScope.of(context).unfocus();
    } catch (e) {
      _showError("Hisoblashda tizimli xatolik yuz berdi. Kiritilgan ma'lumotlarni tekshiring.");
    }
  }

  void _showError(String message) {
    setState(() => _isLoading = false);
    if (mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children:[
              const Icon(Icons.error_outline, color: Colors.white, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          duration: const Duration(seconds: 4),
          elevation: 10,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kTuruncuColor,
      appBar: AppBar(
          title: Text("menu_results".tr()),
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
          titleTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)
      ),
      body: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30))
        ),
        child: SingleChildScrollView(
          child: Column(
              children:[
                const Text(
                    "Jismoniy va nazariy natijalaringizni aniq formatda kiriting.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.w500)
                ),
                const SizedBox(height: 25),
                _buildInput("100 m (Soniya.Millisoniya)", "Masalan: 12.5", _run100Controller, Icons.timer),
                const SizedBox(height: 15),
                _buildInput("1000 m (Daqiqa.Soniya)", "Masalan: 3.15", _run1kmController, Icons.directions_run),
                const SizedBox(height: 15),
                _buildInput("Test (Maksimal 33)", "Masalan: 28", _testScoreController, Icons.quiz),
                const SizedBox(height: 30),
                SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                        onPressed: _isLoading ? null : _calculateAndSave,
                        style: ElevatedButton.styleFrom(
                            backgroundColor: kTuruncuColor,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            elevation: 5
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : Text(
                            "general_save".tr(),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)
                        )
                    )
                ),
                const SizedBox(height: 30),
                if (_totalScore > 0)
                  Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: kTuruncuColor, width: 2),
                          boxShadow:[
                            BoxShadow(color: kTuruncuColor.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 5))
                          ]
                      ),
                      child: Column(
                          children:[
                            const Text("UMUMIY NATIJA", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12)),
                            const SizedBox(height: 5),
                            Text(
                                _totalScore.toStringAsFixed(1),
                                style: const TextStyle(fontSize: 56, fontWeight: FontWeight.w900, color: kTuruncuColor)
                            ),
                            const Divider(),
                            const Text("Maksimal ball: 189.0", style: TextStyle(color: Colors.black54, fontWeight: FontWeight.bold))
                          ]
                      )
                  ),
              ]
          ),
        ),
      ),
    );
  }

  Widget _buildInput(String label, String hint, TextEditingController controller, IconData icon) {
    return TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black),
        decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            labelStyle: TextStyle(color: Colors.grey[600], fontSize: 13),
            prefixIcon: Icon(icon, color: kTuruncuColor),
            filled: true,
            fillColor: const Color(0xFFF5F5F5),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none)
        )
    );
  }
}