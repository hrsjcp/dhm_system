import 'package:shared_preferences/shared_preferences.dart';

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