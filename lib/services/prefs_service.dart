import 'package:shared_preferences/shared_preferences.dart';

class PrefsService {
  static const String keyIsFirstTime = "is_first_time";

  static Future<bool> isFirstTime() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(keyIsFirstTime) ?? true;
  }

  static Future<void> setNotFirstTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyIsFirstTime, false);
  }
}