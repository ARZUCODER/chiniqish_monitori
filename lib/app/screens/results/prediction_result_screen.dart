import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../config/app_theme.dart';

class PredictionResultScreen extends StatelessWidget {
  const PredictionResultScreen({super.key});

  double _calculatePhysicalPoints(Map<String, dynamic> data) {
    double points = 0;

    double run100 = (data['run_100m'] ?? 0).toDouble();
    if (run100 > 0 && run100 < 14) points += 50;
    else if (run100 >= 14 && run100 < 16) points += 30;
    else if (run100 > 0) points += 10;

    if (data['run_3200m'] != null) points += 40;

    return points;
  }

  Future<Map<String, dynamic>> _fetchTotalData() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final physDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('physical_results')
        .doc('latest')
        .get();

    final academicQuery = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('academic_results')
        .orderBy('date', descending: true)
        .limit(1)
        .get();

    double physScore = 0;
    if (physDoc.exists) {
      physScore = _calculatePhysicalPoints(physDoc.data()!);
    }

    int academicScore = 0;
    if (academicQuery.docs.isNotEmpty) {
      academicScore = academicQuery.docs.first.data()['score'];
    }

    return {
      'physical': physScore,
      'academic': academicScore,
      'total': physScore + academicScore
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("OTM Taxmini")),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _fetchTotalData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data ?? {'physical': 0, 'academic': 0, 'total': 0};
          final total = data['total'] as double;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.secondaryColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.primaryColor, width: 2),
                  ),
                  child: Column(
                    children: [
                      const Text("Sizning Jami Ballingiz",
                          style: TextStyle(fontSize: 16, color: AppTheme.textDark)),
                      Text(
                        total.toStringAsFixed(1),
                        style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor
                        ),
                      ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Jismoniy: ${data['physical']}"),
                          Text("Akademik: ${data['academic']}"),
                        ],
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  "Tavsiya etiladigan OTMlar:",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView(
                    children: [
                      _UniversityCard(
                        name: "ADTI (Andijon)",
                        passingScore: 162.8,
                        userScore: total,
                      ),
                      _UniversityCard(
                        name: "DTPI (Jizzax)",
                        passingScore: 148.7,
                        userScore: total,
                      ),
                      _UniversityCard(
                        name: "O'zDJTSU (Chirchiq)",
                        passingScore: 110.0,
                        userScore: total,
                      ),
                    ],
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }
}

class _UniversityCard extends StatelessWidget {
  final String name;
  final double passingScore;
  final double userScore;

  const _UniversityCard({
    required this.name,
    required this.passingScore,
    required this.userScore,
  });

  @override
  Widget build(BuildContext context) {
    final bool isPass = userScore >= passingScore;
    return Card(
      color: isPass ? Colors.green[50] : Colors.red[50],
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(
          isPass ? Icons.check_circle : Icons.cancel,
          color: isPass ? Colors.green : Colors.red,
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("O'tish balli: $passingScore"),
        trailing: Text(
          isPass ? "Tavsiya" : "Yetmaydi",
          style: TextStyle(
            color: isPass ? Colors.green : Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}