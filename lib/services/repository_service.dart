import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:easy_localization/easy_localization.dart';
import 'auth_service.dart';
import '../models/training_plan_model.dart';

class RepositoryService {
  final Box _measurementsBox = Hive.box('measurements');
  final Box _usersBox = Hive.box('users');
  final Box _quizBox = Hive.box('quiz_history');
  final AuthService _auth = AuthService();

  Future<String> _getUid() async {
    return await _auth.getUserId();
  }

  Future<void> saveUserProfile(Map<String, dynamic> data) async {
    final uid = await _getUid();
    await _usersBox.put(uid, data);
  }

  Future<Map<String, dynamic>?> getUserProfile() async {
    final uid = await _getUid();
    if (_usersBox.containsKey(uid)) {
      return Map<String, dynamic>.from(_usersBox.get(uid));
    }
    return null;
  }

  Future<bool> hasUserProfile() async {
    final uid = await _getUid();
    return _usersBox.containsKey(uid);
  }

  Future<void> clearAllData() async {
    final uid = await _getUid();
    await _usersBox.delete(uid);
    await _measurementsBox.clear();
    await _quizBox.clear();
    await _auth.deleteAccount();
  }

  Future<void> saveMeasurement(String type, Map<String, dynamic> data) async {
    final uid = await _getUid();
    final key = '${uid}_$type';

    final Map<String, dynamic> safeData = Map<String, dynamic>.from(data);

    if (!safeData.containsKey('date')) {
      safeData['date'] = DateTime.now().millisecondsSinceEpoch;
    }
    if (!safeData.containsKey('id')) {
      safeData['id'] = DateTime.now().millisecondsSinceEpoch.toString();
    }

    List<dynamic> currentList = _measurementsBox.get(key, defaultValue:[]);
    currentList.add(safeData);
    await _measurementsBox.put(key, currentList);
  }

  Future<List<Map<String, dynamic>>> getMeasurements(String type) async {
    final uid = await _getUid();
    final key = '${uid}_$type';

    List<dynamic> rawList = _measurementsBox.get(key, defaultValue:[]);
    List<Map<String, dynamic>> list = rawList.map((e) => Map<String, dynamic>.from(e)).toList();

    list.sort((a, b) => (a['date'] ?? 0).compareTo(b['date'] ?? 0));
    return list;
  }

  Future<void> deleteMeasurement(String type, String docId) async {
    final uid = await _getUid();
    final key = '${uid}_$type';

    List<dynamic> rawList = _measurementsBox.get(key, defaultValue:[]);
    List<Map<String, dynamic>> list = rawList.map((e) => Map<String, dynamic>.from(e)).toList();

    list.removeWhere((element) => element['id'] == docId);
    await _measurementsBox.put(key, list);
  }

  Future<bool> hasMeasurementForToday(String type) async {
    final list = await getMeasurements(type);
    final now = DateTime.now();
    final todayStr = DateFormat('yyyy-MM-dd').format(now);

    for (var item in list) {
      if (item['date'] != null) {
        final date = DateTime.fromMillisecondsSinceEpoch(item['date']);
        if (DateFormat('yyyy-MM-dd').format(date) == todayStr) {
          return true;
        }
      }
    }
    return false;
  }

  Future<void> saveQuizResult(Map<String, dynamic> resultData) async {
    final uid = await _getUid();
    final key = '${uid}_quiz';

    final Map<String, dynamic> safeData = Map<String, dynamic>.from(resultData);

    safeData['id'] = DateTime.now().millisecondsSinceEpoch.toString();
    if (safeData['date'] == null) {
      safeData['date'] = DateTime.now().millisecondsSinceEpoch;
    }

    List<dynamic> list = _quizBox.get(key, defaultValue:[]);
    list.add(safeData);
    await _quizBox.put(key, list);
  }

  Future<List<Map<String, dynamic>>> getQuizHistory() async {
    final uid = await _getUid();
    final key = '${uid}_quiz';
    List<dynamic> list = _quizBox.get(key, defaultValue:[]);
    return list.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Stream<TrainingPlanModel?> getPlanStream(String planId) async* {
    try {
      final String response = await rootBundle.loadString('assets/data/$planId.json');
      final List<dynamic> data = jsonDecode(response);
      final Map<String, dynamic> planMap = {
        'title': _getTitleKeyById(planId).tr(),
        'category': planId,
        'days': data
      };
      yield TrainingPlanModel.fromMap(planMap, planId);
    } catch (e) {
      yield null;
    }
  }

  Stream<List<ExerciseModel>> getExercisesStream(String category) async* {
    try {
      final String filename = '$category.json';
      final String response = await rootBundle.loadString('assets/data/$filename');
      final List<dynamic> data = jsonDecode(response);
      List<ExerciseModel> exercises = data.map((e) {
        Map<String, dynamic> map = Map<String, dynamic>.from(e);
        if (!map.containsKey('category')) map['category'] = category;
        return ExerciseModel.fromMap(map);
      }).toList();
      yield exercises;
    } catch (e) {
      yield[];
    }
  }

  Stream<List<Map<String, dynamic>>> getUniversitiesStream() async* {
    try {
      final String response = await rootBundle.loadString('assets/data/universities.json');
      final List<dynamic> data = jsonDecode(response);
      yield data.cast<Map<String, dynamic>>();
    } catch (e) {
      yield[];
    }
  }

  Future<List<Map<String, dynamic>>> generateSmartQuiz() async {
    List<Map<String, dynamic>> finalQuizList =[];
    final uid = await _getUid();
    final seenKey = '${uid}_seen_quiz_questions';
    List<dynamic> seenIds = _quizBox.get(seenKey, defaultValue:[]);

    Future<List<Map<String, dynamic>>> getSubjectQuestions(String filename, String subject) async {
      try {
        final String jsonString = await rootBundle.loadString('assets/data/$filename');
        final List<dynamic> jsonList = jsonDecode(jsonString);

        List<Map<String, dynamic>> subjectList =[];
        for (var item in jsonList) {
          if (item is Map<String, dynamic>) {
            item['subject'] = subject;
            if (!item.containsKey('id')) {
              item['id'] = item['question'].hashCode.toString();
            }
            subjectList.add(item);
          }
        }

        var available = subjectList.where((q) => !seenIds.contains(q['id'])).toList();

        if (available.length < 10) {
          seenIds.removeWhere((id) => subjectList.any((q) => q['id'] == id));
          available = subjectList;
        }

        final random = Random(DateTime.now().microsecondsSinceEpoch);
        available.shuffle(random);
        var selected = available.take(10).toList();

        for (var q in selected) {
          seenIds.add(q['id']);
          List<String> variants = List<String>.from(q['variants']);
          int oldCorrectIndex = q['correctAnswer'] ?? q['correct_index'] ?? 0;
          String correctStr = variants[oldCorrectIndex];

          variants.shuffle(random);
          int newCorrectIndex = variants.indexOf(correctStr);

          q['variants'] = variants;
          q['correctAnswer'] = newCorrectIndex;
          q['correct_index'] = newCorrectIndex;
        }

        return selected;
      } catch (e) {
        return[];
      }
    }

    finalQuizList.addAll(await getSubjectQuestions('ona_tili.json', 'ona_tili'));
    finalQuizList.addAll(await getSubjectQuestions('matem.json', 'matem'));
    finalQuizList.addAll(await getSubjectQuestions('tarix.json', 'tarix'));

    await _quizBox.put(seenKey, seenIds);

    return finalQuizList;
  }

  String _getTitleKeyById(String id) {
    if (id == 'plan_4_month') return "plan_title_4_month";
    if (id == 'plan_3_month') return "plan_title_3_month";
    if (id == 'plan_2_month') return "plan_title_2_month";
    return "plan_title_default";
  }
}