

import 'package:dhm_system/auth_pages/signup_page.dart';
import 'package:dhm_system/controllers/AuthController.dart';
import 'package:dhm_system/database/AuthDB.dart';
import 'package:dhm_system/drawer_pages/home_page.dart';
import 'package:dhm_system/services/CustomFlushBar.dart';
import 'package:dhm_system/database/ActivityDB.dart';
import 'package:dhm_system/services/activity_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sms_sender/sms_sender.dart';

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
  final TextEditingController _phoneController = TextEditingController();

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

  Future<void> _showForgotCredentialDialog() async {
    _phoneController.clear();
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Forgot Credentials'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Enter your registered contact number to receive your email and password via SMS.',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Contact Number',
                  hintText: 'Enter your phone number',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                await _handleForgotCredential();
              },
              child: const Text('Send'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleForgotCredential() async {
    final phone = _phoneController.text.trim();
    
    if (phone.isEmpty) {
      showCustomToast(context, 'Please enter your contact number');
      return;
    }

    try {
      final user = await authDBHandler.getUserByPhone(phone);
      
      if (user != null) {
        final email = user['email'] as String;
        final password = user['password'] as String;
        final message = 'Your credentials:\nEmail: $email\nPassword: $password';
        
        // Get available SIM cards
        List<Map<String, dynamic>> simCards = await SmsSender.getSimCards();
        
        if (simCards.isNotEmpty) {
          await SmsSender.sendSms(
            phoneNumber: phone,
            message: message,
            simSlot: simCards[0]['simSlot'],
          );
          
          addActivityIntoDatabase(
            "Credentials Sent",
            "Credentials sent to ******${phone.substring(6)}"
          );
          
          Navigator.of(context).pop();
          showCustomToast(context, 'Credentials sent to your phone number');
        } else {
          showCustomToast(context, 'No SIM card available');
        }
      } else {
        showCustomToast(context, 'Not registered contact number');
      }
    } catch (e) {
      showCustomToast(context, 'Error: $e');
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
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.center,
                child: InkWell(
                  onTap: () async {
                    await _showForgotCredentialDialog();
                  },
                  child: Text(
                    'Forgot Credentials?',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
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