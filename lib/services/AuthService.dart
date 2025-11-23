import 'package:dhm_system/database/ActivityDB.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dhm_system/database/AuthDB.dart';
import 'package:dhm_system/database/ConfigureDB.dart';
import 'package:dhm_system/controllers/AuthController.dart';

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
  final authController = AuthController();

  List<Map<String, dynamic>> configureData = await configureDBHandler.getAllData();
  List<Map<String, dynamic>> activityData = await activityDBHandler.getAllData();
  List<Map<String, dynamic>> userData = await authDBHandler.getAllData();

  configureData.forEach((data) async {
    await configureDBHandler.deleteData(data['id']);
  });

  print("BEFORE: $activityData");
  activityData.forEach((data) async {
    await activityDBHandler.deleteData(data['id']);
  });
  print("AFTER: ${await activityDBHandler.getAllData()}");

  userData.forEach((data) async {
    await authDBHandler.deleteData(data['id']);
  });

  await LogoutUser();
  authController.logout();
}