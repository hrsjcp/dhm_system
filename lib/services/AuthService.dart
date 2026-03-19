import 'package:dhm_system/database/ActivityDB.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dhm_system/database/AuthDB.dart';
import 'package:dhm_system/database/ConfigureDB.dart';
import 'package:dhm_system/controllers/AuthController.dart';
import 'package:get/get.dart';

Future<void> SaveLogin(String email) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('loggedInUser', email);
}

Future<String?> GetLoggedInUser() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('loggedInUser');
}

Future<void> LogoutUser() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('loggedInUser');
}

void removeUserAccountPermanently() async {
  final ConfigureDBHandler configureDBHandler = ConfigureDBHandler();
  final AuthDBHandler authDBHandler = AuthDBHandler();
  final ActivityDBHandler activityDBHandler = ActivityDBHandler();
  final authController = Get.find<AuthController>();
  
  await configureDBHandler.clearAllConfigureData();
  await activityDBHandler.clearAllActivityData();
  await authDBHandler.clearUserData();

  await LogoutUser();
  await authController.logout();
}
