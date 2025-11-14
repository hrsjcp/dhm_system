import 'package:get/get.dart';

class AuthController extends GetxController {  
  // Reactive variable for login status
  var isLoggedIn = false.obs;

  // Function to login
  void login() {
    isLoggedIn.value = true;
  }

  // Function to logout
  void logout() {
    isLoggedIn.value = false;
  }
}