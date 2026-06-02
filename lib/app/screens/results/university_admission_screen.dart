import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../config/constants.dart';
import '../../../services/repository_service.dart';
import '../../widgets/info_header.dart';

class UniversityAdmissionScreen extends StatefulWidget {
  const UniversityAdmissionScreen({super.key});

  @override
  State<UniversityAdmissionScreen> createState() => _UniversityAdmissionScreenState();
}

class _UniversityAdmissionScreenState extends State<UniversityAdmissionScreen> with TickerProviderStateMixin {
  final RepositoryService repo = RepositoryService();
  TabController? _tabController;
  List<String> _years = [];
  double _myScore = 0.0;

  @override
  void initState() {
    super.initState();
    _loadUserScore();
  }

  Future<void> _loadUserScore() async {
    final profile = await repo.getUserProfile();
    if (profile != null && mounted) {
      setState(() {
        _myScore = (profile['lastTotalScore'] ?? 0.0).toDouble();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kTuruncuColor,
      appBar: AppBar(title: Text("menu_university".tr()), backgroundColor: Colors.transparent, iconTheme: const IconThemeData(color: Colors.white), titleTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: repo.getUniversitiesStream(),
        builder: (context, uniSnap) {
          if (!uniSnap.hasData) return const Center(child: CircularProgressIndicator(color: Colors.white));
          final universities = uniSnap.data!;
          if (universities.isEmpty) return const Center(child: Text("Ma'lumot topilmadi", style: TextStyle(color: Colors.white)));

          final Set<String> yearSet = {};
          for (var u in universities) {
            final history = u['history'] as List? ?? [];
            for (var h in history) yearSet.add(h['year']);
          }
          final newYears = yearSet.toList()..sort((a, b) => b.compareTo(a));

          if (_years.length != newYears.length || !_years.every((element) => newYears.contains(element))) {
            _years = newYears;
            _tabController = TabController(length: _years.length, vsync: this);
          }

          if (_years.isEmpty) return const Center(child: Text("Ma'lumot topilmadi", style: TextStyle(color: Colors.white)));

          return Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text("Sizning ballingiz:", style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold)), Text(_myScore.toString(), style: const TextStyle(color: kTuruncuColor, fontSize: 24, fontWeight: FontWeight.w900))]),
              ),
              Container(margin: const EdgeInsets.only(bottom: 10), child: TabBar(controller: _tabController, isScrollable: true, indicatorColor: Colors.white, labelColor: Colors.white, unselectedLabelColor: Colors.white70, labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), tabs: _years.map((y) => Tab(text: y)).toList())),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(color: Color(0xFFF5F5F5), borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
                  child: Column(children: [
                    const InfoHeader(title: "KIRISH BALLARI", description: "Jismoniy madaniyat yo'nalishi bo'yicha o'tgan yillardagi kirish ballari.", icon: Icons.school),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: _years.map((year) {
                          final yearlyUnis = universities.where((u) {
                            final history = u['history'] as List? ?? [];
                            return history.any((h) => h['year'] == year);
                          }).toList();
                          yearlyUnis.sort((a, b) => (a['name'] as String).compareTo(b['name'] as String));
                          return ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16), itemCount: yearlyUnis.length,
                            itemBuilder: (context, index) {
                              final uni = yearlyUnis[index];
                              final historyItem = (uni['history'] as List).firstWhere((h) => h['year'] == year);
                              final double grant = (historyItem['grant'] as num).toDouble();
                              final double contract = (historyItem['contract'] as num).toDouble();
                              String statusText = "BALL YETMAYDI";
                              Color statusColor = Colors.red;
                              IconData statusIcon = Icons.cancel;
                              if (grant > 0 && _myScore >= grant) { statusText = "GRANTGA KIRISHINGIZ MUMKIN"; statusColor = Colors.green; statusIcon = Icons.check_circle; }
                              else if (contract > 0 && _myScore >= contract) { statusText = "KONTRAKTGA KIRISHINGIZ MUMKIN"; statusColor = Colors.orange; statusIcon = Icons.info; }
                              return Card(margin: const EdgeInsets.only(bottom: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), color: Colors.white, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(uni['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)), Text(uni['region'], style: const TextStyle(color: Colors.grey, fontSize: 12)), const Divider(height: 20), Row(children: [Expanded(child: _buildScoreBox("GRANT", grant, Colors.green, _myScore)), const SizedBox(width: 10), Expanded(child: _buildScoreBox("KONTRAKT", contract, Colors.orange, _myScore))]), const SizedBox(height: 15), Container(padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12), decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: statusColor.withOpacity(0.3))), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(statusIcon, color: statusColor, size: 18), const SizedBox(width: 8), Flexible(child: Text(statusText, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12), textAlign: TextAlign.center))]))])));
                            },
                          );
                        }).toList(),
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildScoreBox(String label, double score, Color color, double myScore) {
    bool passed = score > 0 && myScore >= score;
    return Container(padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12), decoration: BoxDecoration(color: passed ? color.withOpacity(0.2) : color.withOpacity(0.05), borderRadius: BorderRadius.circular(10), border: Border.all(color: passed ? color : color.withOpacity(0.3), width: passed ? 1.5 : 1)), child: Column(children: [Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 10)), Text(score > 0 ? score.toString() : "-", style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 18))]));
  }
}