import 'package:dhm_system/auth_pages/login_page.dart';
import 'package:dhm_system/database/ActivityDB.dart';
import 'package:dhm_system/services/CustomFlushBar.dart';
import 'package:dhm_system/services/activity_functions.dart';
import 'package:flutter/material.dart';
import 'package:dhm_system/database/AuthDB.dart';
import 'package:intl/intl.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final AuthDBHandler authDBHandler = AuthDBHandler();
  final ActivityDBHandler activityDBHandler = ActivityDBHandler();

  final _formKey = GlobalKey<FormState>();
  bool isPhoneValid = false;
  final Map<String, String?> _formData = {
    'name': null,
    'email': null,
    'password': null,
    'role': null,
    'short_description': null,
    'phone': null,
    'address': null,
  };

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      String formattedDate = DateFormat('MMM yyyy').format(DateTime.now());
      try {
        var user = await authDBHandler.insertUserData({
          'name': _formData['name'],
          'email': _formData['email'],
          'password': _formData['password'],
          'role': _formData['role'],
          'short_description': _formData['short_description'],
          'phone': _formData['phone'],
          'address': _formData['address'],
          'status': "Active",
          'created_at': formattedDate,
        });
        if (user == -1) {
          showCustomToast(
            context,
            "A user account already exists. Please log in instead.",
          );
        } else {
          addActivityIntoDatabase("Account Created", "You have created your new account!");
          showCustomToast(context, "Signup successful. Redirecting to login...");
          // Navigate to Login page after successful signup
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
              );
            }
          });
        }
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error signing up: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Signup Page')),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Name'),
                textInputAction: TextInputAction.next,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter a name'
                    : null,
                onSaved: (v) => _formData['name'] = v?.trim(),
                maxLength: 30,
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                maxLength: 40,
                validator: (v) {
                  if (v == null || v.trim().isEmpty)
                    return 'Please enter an email';
                  final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                  return emailRegex.hasMatch(v.trim())
                      ? null
                      : 'Enter a valid email';
                },
                onSaved: (v) => _formData['email'] = v?.trim(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Password'),
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.visiblePassword,
                obscureText: true,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter a password'
                    : null,
                onSaved: (v) => _formData['password'] = v?.trim(),
                maxLength: 30,
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Role'),
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.next,
                maxLength: 30,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter a role'
                    : null,
                onSaved: (v) => _formData['role'] = v?.trim(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Short description',
                ),
                maxLines: 3,
                maxLength: 200,
                textInputAction: TextInputAction.next,
                onSaved: (v) => _formData['short_description'] = v?.trim(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Phone (Do not use country code)',
                ),
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                maxLength: 10,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Please enter a phone number';
                  }
                  if (v.length != 10) {
                    return 'Phone number must be exactly 10 digits';
                  }
                  return null;
                },
                onChanged: (value) {
                  setState(() {
                    isPhoneValid = value.length == 10;
                  });
                },
                onSaved: (v) => _formData['phone'] = v?.trim(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Address'),
                keyboardType: TextInputType.streetAddress,
                textInputAction: TextInputAction.done,
                maxLength: 100,
                onSaved: (v) => _formData['address'] = v?.trim(),
              ),
              const SizedBox(height: 12),
              if (isPhoneValid)
                ElevatedButton(
                  onPressed: () async {
                    await _submitForm();
                  },
                  child: const Text('Sign up'),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Align(
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Already have an account? ',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      InkWell(
                        onTap: () async {
                          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginPage()));
                        },
                        child: Text(
                          'Login',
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
