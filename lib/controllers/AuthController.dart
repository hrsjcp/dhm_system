import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dhm_system/database/AuthDB.dart';

class AuthController extends GetxController {
  final isLoggedIn = false.obs;
  final userId = RxnInt();
  final isLoading = true.obs;
  final userName = ''.obs;
  final userEmail = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _restoreLoginState();
  }

  Future<void> _restoreLoginState() async {
    final prefs = await SharedPreferences.getInstance();
    isLoggedIn.value = prefs.getBool('isLoggedIn') ?? false;
    userId.value = prefs.getInt('userId');
    
    if (isLoggedIn.value && userId.value != null) {
      await _loadUserDetails(userId.value!);
    }
    
    isLoading.value = false;
  }

  Future<void> login(int uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setInt('userId', uid);

    userId.value = uid;
    isLoggedIn.value = true;
    
    await _loadUserDetails(uid);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    userId.value = null;
    isLoggedIn.value = false;
    userName.value = '';
    userEmail.value = '';
    
    // Force refresh of any reactive widgets
    update();
  }

  Future<void> _loadUserDetails(int userId) async {
    try {
      final authDBHandler = AuthDBHandler();
      final userData = await authDBHandler.getAllData();
      
      if (userData.isNotEmpty) {
        final user = userData.firstWhere((user) => user['id'] == userId, orElse: () => {});
        if (user.isNotEmpty) {
          userName.value = user['name'] ?? '';
          userEmail.value = user['email'] ?? '';
        }
      }
    } catch (e) {
      print('Error loading user details: $e');
    }
  }
}
