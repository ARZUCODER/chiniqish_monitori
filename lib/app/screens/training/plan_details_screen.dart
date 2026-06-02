import 'package:flutter/material.dart';
import '../../../config/constants.dart';
import '../../../models/training_plan_model.dart';
import '../../../services/repository_service.dart';
import 'workout_detail_screen.dart';

class PlanDetailsScreen extends StatelessWidget {
  final String title;
  final String planId;

  const PlanDetailsScreen({super.key, required this.title, required this.planId});

  @override
  Widget build(BuildContext context) {
    final RepositoryService repo = RepositoryService();

    return Scaffold(
      backgroundColor: kTuruncuColor,
      appBar: AppBar(
        title: Text(title.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(color: Colors.white),
      ),
      body: Container(
        margin: const EdgeInsets.only(top: 10),
        decoration: const BoxDecoration(
          color: Color(0xFFF5F5F5),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: StreamBuilder<TrainingPlanModel?>(
          stream: repo.getPlanStream(planId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: kTuruncuColor));
            }

            if (!snapshot.hasData || snapshot.data == null) {
              return const Center(child: Text("Reja topilmadi"));
            }

            final plan = snapshot.data!;

            return ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: plan.days.length,
              itemBuilder: (context, index) {
                final day = plan.days[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 3,
                  color: Colors.white,
                  child: ExpansionTile(
                    initiallyExpanded: false,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    backgroundColor: Colors.white,
                    collapsedBackgroundColor: Colors.white,
                    leading: CircleAvatar(
                      backgroundColor: kTuruncuColor.withOpacity(0.1),
                      child: Text("${index + 1}", style: const TextStyle(color: kTuruncuColor, fontWeight: FontWeight.bold)),
                    ),
                    title: Text(day.dayName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black)),
                    subtitle: day.title.isNotEmpty ? Text(day.title, style: const TextStyle(fontSize: 12, color: Colors.grey)) : null,
                    children: day.exercises.map((ex) {
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(10)
                          ),
                          child: const Icon(Icons.fitness_center, size: 20, color: kTuruncuColor),
                        ),
                        title: Text(ex.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                        subtitle: Text(ex.duration, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => WorkoutDetailScreen(
                                data: ex.toMap(),
                              ),
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}