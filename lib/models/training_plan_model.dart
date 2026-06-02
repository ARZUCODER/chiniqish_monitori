class TrainingPlanModel {
  final String id;
  final String title;
  final String category;
  final List<PlanDayModel> days;

  TrainingPlanModel({
    required this.id,
    required this.title,
    required this.category,
    required this.days,
  });

  factory TrainingPlanModel.fromMap(Map<String, dynamic> map, String docId) {
    return TrainingPlanModel(
      id: docId,
      title: map['title'] ?? '',
      category: map['category'] ?? '',
      days: map['days'] != null
          ? (map['days'] as List).map((x) => PlanDayModel.fromMap(x)).toList()
          : [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'category': category,
      'days': days.map((x) => x.toMap()).toList(),
    };
  }
}

class PlanDayModel {
  final String dayName;
  final String title;
  final List<ExerciseModel> exercises;

  PlanDayModel({
    required this.dayName,
    required this.title,
    required this.exercises,
  });

  factory PlanDayModel.fromMap(Map<String, dynamic> map) {
    return PlanDayModel(
      dayName: map['dayName'] ?? '',
      title: map['title'] ?? '',
      exercises: map['exercises'] != null
          ? (map['exercises'] as List).map((x) => ExerciseModel.fromMap(x)).toList()
          : [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'dayName': dayName,
      'title': title,
      'exercises': exercises.map((x) => x.toMap()).toList(),
    };
  }
}

class ExerciseModel {
  final String title;
  final String duration;
  final String description;
  final String videoUrl;
  final String imageUrl;

  ExerciseModel({
    required this.title,
    this.duration = '',
    this.description = '',
    this.videoUrl = '',
    this.imageUrl = '',
  });

  factory ExerciseModel.fromMap(Map<String, dynamic> map) {
    return ExerciseModel(
      title: map['title'] ?? '',
      duration: map['duration'] ?? map['amount'] ?? '',
      description: map['description'] ?? map['info'] ?? '',
      videoUrl: map['videoUrl'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'duration': duration,
      'description': description,
      'videoUrl': videoUrl,
      'imageUrl': imageUrl,
    };
  }
}