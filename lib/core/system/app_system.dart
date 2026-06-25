import 'package:presen_app/core/constant/app_key.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSystem {
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getBool(AppKey.IS_LOGGED_IN) ?? false;
  }

  static Future<void> setIsLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();

    prefs.setBool(AppKey.IS_LOGGED_IN, true);
  }

  static Future<int> getCurrentId() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getInt(AppKey.USER_ID) ?? 0;
  }

  static Future<void> setCurrentId(int id) async {
    final prefs = await SharedPreferences.getInstance();

    prefs.setInt(AppKey.USER_ID, id);
  }

  static Future<String?> getCurrentImagePath() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString(AppKey.USER_IMAGE);
  }

  static Future<void> setCurrentImagePath(String? imagePath) async {
    final prefs = await SharedPreferences.getInstance();

    if(imagePath == null) return;

    prefs.setString(AppKey.USER_IMAGE, imagePath);
  }

  static Future<void> deleteCurrentImagePath() async {
    final prefs = await SharedPreferences.getInstance();

    prefs.remove(AppKey.USER_IMAGE);
  }

  static Future<String?> getCurrentName() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString(AppKey.USER_NAME);
  }

  static Future<void> setCurrentName(String name) async {
    final prefs = await SharedPreferences.getInstance();

    prefs.setString(AppKey.USER_NAME, name);
  }

  static Future<String?> getCurrentPosition() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString(AppKey.USER_POSITION);
  }

  static Future<void> setCurrentPosition(String position) async {
    final prefs = await SharedPreferences.getInstance();

    prefs.setString(AppKey.USER_POSITION, position);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();

    prefs.clear();
  }

  static Future<int> getCurrentPresenId() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getInt(AppKey.PRESEN_ID) ?? 0;
  }

  static Future<void> setCurrentPresenId(int id) async {
    final prefs = await SharedPreferences.getInstance();

    prefs.setInt(AppKey.PRESEN_ID, id);
  }
}
