import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthController extends GetxController {
  final isLoggedIn = false.obs;
  final userId = RxnInt();
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    _restoreLoginState();
  }

  Future<void> _restoreLoginState() async {
    final prefs = await SharedPreferences.getInstance();
    isLoggedIn.value = prefs.getBool('isLoggedIn') ?? false;
    userId.value = prefs.getInt('userId');
    isLoading.value = false;
  }

  Future<void> login(int uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setInt('userId', uid);

    userId.value = uid;
    isLoggedIn.value = true;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    userId.value = null;
    isLoggedIn.value = false;
  }
}
