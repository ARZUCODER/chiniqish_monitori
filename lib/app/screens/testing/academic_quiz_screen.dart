import 'dart:async';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../config/constants.dart';
import '../../../services/repository_service.dart';
import 'quiz_history_screen.dart';
import 'quiz_result_screen.dart';

class AcademicQuizScreen extends StatefulWidget {
  const AcademicQuizScreen({super.key});

  @override
  State<AcademicQuizScreen> createState() => _AcademicQuizScreenState();
}

class _AcademicQuizScreenState extends State<AcademicQuizScreen> {
  final RepositoryService _repo = RepositoryService();
  List<Map<String, dynamic>> _allQuestions =[];
  int _currentIndex = 0;
  bool _isLoading = true;
  bool _isAnswered = false;
  int? _selectedOptionIndex;
  final Stopwatch _stopwatch = Stopwatch();

  int _onaTiliCorrect = 0;
  int _matemCorrect = 0;
  int _tarixCorrect = 0;
  int _totalWrong = 0;
  int get _totalCorrect => _onaTiliCorrect + _matemCorrect + _tarixCorrect;

  @override
  void initState() {
    super.initState();
    _loadAndGenerateQuiz();
  }

  Future<void> _loadAndGenerateQuiz() async {
    try {
      final finalQuiz = await _repo.generateSmartQuiz();

      if (mounted) {
        setState(() {
          _allQuestions = finalQuiz;
          _isLoading = false;
        });
        if (_allQuestions.isNotEmpty) {
          _stopwatch.start();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _checkAnswer(int index) {
    if (_isAnswered) return;
    final currentQ = _allQuestions[_currentIndex];
    final bool isCorrect = index == (currentQ['correctAnswer'] ?? currentQ['correct_index']);

    if (isCorrect) {
      String subj = currentQ['subject'];
      if (subj == 'ona_tili') _onaTiliCorrect++;
      else if (subj == 'matem') _matemCorrect++;
      else if (subj == 'tarix') _tarixCorrect++;
    } else {
      _totalWrong++;
    }
    setState(() {
      _isAnswered = true;
      _selectedOptionIndex = index;
    });
  }

  void _nextQuestion() {
    if (_currentIndex < _allQuestions.length - 1) {
      setState(() {
        _currentIndex++;
        _isAnswered = false;
        _selectedOptionIndex = null;
      });
    } else {
      _finishQuiz();
    }
  }

  void _finishQuiz() async {
    _stopwatch.stop();

    final Map<String, dynamic> resultData = {
      'ona_tili': _onaTiliCorrect,
      'matem': _matemCorrect,
      'tarix': _tarixCorrect,
      'total_correct': _totalCorrect,
      'total_questions': _allQuestions.length,
      'time_seconds': _stopwatch.elapsed.inSeconds,
      'date': DateTime.now().millisecondsSinceEpoch,
    };

    await _repo.saveQuizResult(resultData);

    if (mounted) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => QuizResultScreen(data: resultData)));
    }
  }

  String _getSubjectTitle(String key) {
    if (key == 'ona_tili') return "quiz_subject_ona_tili".tr();
    if (key == 'matem') return "quiz_subject_matem".tr();
    return "quiz_subject_tarix".tr();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Container(
          decoration: const BoxDecoration(gradient: kMainBackgroundGradient),
          child: const Center(child: CircularProgressIndicator(color: Colors.white))
      );
    }

    if (_allQuestions.isEmpty) {
      return Scaffold(
          appBar: AppBar(backgroundColor: kTuruncuColor, elevation: 0),
          body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children:[
                  const Icon(Icons.error_outline, size: 50, color: Colors.grey),
                  const SizedBox(height: 10),
                  const Text("Testlar bazasi topilmadi", style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 5),
                  Text("Iltimos, ilovani qayta ishga tushiring.", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                ],
              )
          )
      );
    }

    final currentQ = _allQuestions[_currentIndex];
    final variants = currentQ['variants'] as List;
    final correctIndex = (currentQ['correctAnswer'] ?? currentQ['correct_index']) as int;

    return Scaffold(
      backgroundColor: kTuruncuColor,
      appBar: AppBar(
          title: Text(_getSubjectTitle(currentQ['subject'])),
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
          iconTheme: const IconThemeData(color: Colors.white),
          actions:[
            IconButton(icon: const Icon(Icons.history, size: 28), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QuizHistoryScreen())))
          ]
      ),
      body: Column(
        children:[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children:[Text("quiz_question_count".tr(args: ['${_currentIndex + 1}', '${_allQuestions.length}']), style: const TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.bold)), Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)), child: Row(children:[const Icon(Icons.check_circle, color: Colors.greenAccent, size: 20), const SizedBox(width: 5), Text("$_totalCorrect", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), const SizedBox(width: 15), const Icon(Icons.cancel, color: Colors.redAccent, size: 20), const SizedBox(width: 5), Text("$_totalWrong", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))]))]),
          ),
          Expanded(
            child: Container(
              width: double.infinity, padding: const EdgeInsets.all(24), decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
              child: SingleChildScrollView(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(currentQ['question'], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black)),
                  const SizedBox(height: 24),
                  ...List.generate(variants.length, (index) {
                    Color boxColor = Colors.grey[100]!;
                    Color borderColor = Colors.transparent;
                    IconData? icon;
                    if (_isAnswered) {
                      if (index == correctIndex) { boxColor = Colors.green.withOpacity(0.1); borderColor = Colors.green; icon = Icons.check_circle; }
                      else if (index == _selectedOptionIndex) { boxColor = Colors.red.withOpacity(0.1); borderColor = Colors.red; icon = Icons.cancel; }
                    } else if (_selectedOptionIndex == index) { boxColor = kTuruncuColor.withOpacity(0.1); borderColor = kTuruncuColor; }
                    return GestureDetector(
                      onTap: () => _checkAnswer(index),
                      child: Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: boxColor, borderRadius: BorderRadius.circular(15), border: Border.all(color: borderColor, width: 2)), child: Row(children:[Expanded(child: Text(variants[index].toString(), style: const TextStyle(fontSize: 16, color: Colors.black))), if (icon != null) Icon(icon, color: borderColor)])),
                    );
                  }),
                  if (_isAnswered) ...[
                    const SizedBox(height: 20),
                    if (currentQ['explanation'] != null) Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.blue.withOpacity(0.3))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[Text("quiz_explanation".tr(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)), const SizedBox(height: 5), Text(currentQ['explanation'] ?? "", style: const TextStyle(color: Colors.black87))])),
                    const SizedBox(height: 20),
                    SizedBox(width: double.infinity, height: 55, child: ElevatedButton(onPressed: _nextQuestion, style: ElevatedButton.styleFrom(backgroundColor: kTuruncuColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))), child: Text(_currentIndex == _allQuestions.length - 1 ? "quiz_finish_button".tr() : "quiz_next".tr(), style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold))))
                  ]
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}