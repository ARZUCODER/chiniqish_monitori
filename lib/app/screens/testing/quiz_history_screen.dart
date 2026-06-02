import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../config/constants.dart';
import '../../../services/repository_service.dart';

class QuizHistoryScreen extends StatefulWidget {
  const QuizHistoryScreen({super.key});

  @override
  State<QuizHistoryScreen> createState() => _QuizHistoryScreenState();
}

class _QuizHistoryScreenState extends State<QuizHistoryScreen> {
  final RepositoryService _repo = RepositoryService();
  List<Map<String, dynamic>> _docs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final data = await _repo.getQuizHistory();
    if(mounted) {
      setState(() {
        _docs = data;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: kTuruncuColor,
        appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
        body: const Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    if (_docs.isEmpty) {
      return Scaffold(
          backgroundColor: kTuruncuColor,
          appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              iconTheme: const IconThemeData(color: Colors.white)
          ),
          body: const Center(child: Text("Tarix mavjud emas", style: TextStyle(color: Colors.white)))
      );
    }

    final reversedDocs = _docs.reversed.toList();

    // Grafik uchun nuqtalar
    List<FlSpot> spots = [];
    for (int i = 0; i < _docs.length; i++) {
      final score = (_docs[i]['total_correct'] as num).toDouble();
      spots.add(FlSpot(i.toDouble(), score));
    }

    return Scaffold(
      backgroundColor: kTuruncuColor,
      appBar: AppBar(
          title: Text("quiz_history_title".tr()),
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
          titleTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)
      ),
      body: Column(
        children: [
          // Grafik
          if (spots.isNotEmpty)
            Container(
              height: 200,
              padding: const EdgeInsets.all(20),
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white24)
              ),
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: Colors.white,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(show: true, color: Colors.white.withOpacity(0.2)),
                    ),
                  ],
                ),
              ),
            ),

          Expanded(
            child: Container(
              margin: const EdgeInsets.only(top: 20),
              decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
              child: ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: reversedDocs.length,
                itemBuilder: (context, index) {
                  final data = reversedDocs[index];
                  DateTime date = DateTime.now();
                  if (data['date'] != null) {
                    date = DateTime.fromMillisecondsSinceEpoch(data['date']);
                  }

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                        border: Border.all(color: Colors.grey.shade100)
                    ),
                    child: Column(
                        children: [
                          Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(DateFormat('dd.MM.yyyy HH:mm').format(date), style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                Text("${data['total_correct']} / ${data['total_questions']}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: kTuruncuColor))
                              ]
                          ),
                          const Divider(height: 20),
                          Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _miniStat("Ona Tili", data['ona_tili']),
                                _miniStat("Matem", data['matem']),
                                _miniStat("Tarix", data['tarix'])
                              ]
                          ),
                        ]
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, int score) {
    return Column(children: [Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)), Text("$score", style: const TextStyle(fontWeight: FontWeight.bold))]);
  }
}