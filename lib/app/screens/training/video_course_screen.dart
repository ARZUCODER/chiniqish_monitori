import 'package:flutter/material.dart';
import '../../../config/constants.dart';
import '../../../models/training_plan_model.dart';
import '../../../services/repository_service.dart';
import 'workout_detail_screen.dart';

class VideoCourseScreen extends StatelessWidget {
  final String title;
  final String category;

  const VideoCourseScreen({
    super.key,
    required this.title,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    final RepositoryService repo = RepositoryService();

    return Container(
      decoration: const BoxDecoration(gradient: kMainBackgroundGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.white),
          titleTextStyle: const TextStyle(color: Colors.white),
        ),
        body: StreamBuilder<List<ExerciseModel>>(
          stream: repo.getExercisesStream(category),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: Colors.white));
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(
                child: Text("Videolar topilmadi", style: TextStyle(color: Colors.white)),
              );
            }

            final videos = snapshot.data!;
            videos.sort((a, b) {
              final numA = int.tryParse(a.title.split('.').first) ?? 999;
              final numB = int.tryParse(b.title.split('.').first) ?? 999;
              return numA.compareTo(numB);
            });

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: videos.length,
              itemBuilder: (context, index) {
                final data = videos[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 2,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => WorkoutDetailScreen(data: data.toMap()),
                        ),
                      );
                    },
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: kOrangeDark.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        "${index + 1}",
                        style: const TextStyle(color: kOrangeDark, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                    title: Text(
                      data.title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    subtitle: Text(
                      data.duration.isNotEmpty ? data.duration : "Vaqti ko'rsatilmagan",
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                    trailing: const Icon(Icons.play_circle_fill, color: kOrangeDark, size: 30),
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