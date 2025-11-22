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
  final configureDBHandler = ConfigureDBHandler();
  final authDBHandler = AuthDBHandler();
  final authController = AuthController();

  List<Map<String, dynamic>> configureData = await configureDBHandler.getAllData();
  List<Map<String, dynamic>> userData = await authDBHandler.getAllData();

  configureData.forEach((data) async {
    await configureDBHandler.deleteData(data['id']);
  });

  userData.forEach((data) async {
    await authDBHandler.deleteData(data['id']);
  });

  await LogoutUser();
  authController.logout();
}