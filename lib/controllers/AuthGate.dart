import 'package:dhm_system/auth_pages/login_page.dart';
import 'package:dhm_system/controllers/AuthController.dart';
import 'package:dhm_system/drawer_pages/home_page.dart';
import 'package:dhm_system/main.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AuthGate extends StatelessWidget {
  final AuthController auth = Get.find();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (auth.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      return auth.isLoggedIn.value
          ? HomePage(userId: auth.userId.value!)
          : LoginPage();
    });
  }
}
