

import 'package:dhm_system/auth_pages/signup_page.dart';
import 'package:dhm_system/controllers/AuthController.dart';
import 'package:dhm_system/database/AuthDB.dart';
import 'package:dhm_system/drawer_pages/home_page.dart';
import 'package:dhm_system/services/CustomFlushBar.dart';
import 'package:dhm_system/database/ActivityDB.dart';
import 'package:dhm_system/services/activity_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  final AuthDBHandler authDBHandler = AuthDBHandler();
  final AuthController authController = Get.find<AuthController>();
  final ActivityDBHandler activityDBHandler = ActivityDBHandler();

  final _formKey = GlobalKey<FormState>();
  final Map<String, String?> _formData = {
    'email': null,
    'password': null
  };

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      try {
        final user = await authDBHandler.loginUser(_formData['email']!, _formData['password']!);
        print(user);
        if(user != null) {
          final userId = user['id'] as int; // or fetch the user ID from database based on email
          authController.login(userId);
          Get.offAll(() => HomePage());
          addActivityIntoDatabase("Logged In", "You have loggedIn into your account!");
          showCustomToast(context, "Login successful. Welcome!");
        } else {
          showCustomToast(context, 'Login Failed - Invalid email or password.');
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error signing up: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login Page'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                maxLength: 40,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Please enter an email';
                  final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                  return emailRegex.hasMatch(v.trim()) ? null : 'Enter a valid email';
                },
                onSaved: (v) => _formData['email'] = v?.trim(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Password'),
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.visiblePassword,
                obscureText: true,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter a password' : null,
                onSaved: (v) => _formData['password'] = v?.trim(),
                maxLength: 30,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  await _submitForm();
                },
                child: const Text('Login'),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Align(
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Don\'t have an account? ',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      InkWell(
                        onTap: () async {
                          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => SignupPage()));
                        },
                        child: Text(
                          'Signup',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}