import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:dhm_system/database/AuthDB.dart';
import 'package:dhm_system/database/ActivityDB.dart';
import 'package:dhm_system/services/CustomFlushBar.dart';
import 'package:dhm_system/services/activity_functions.dart';
import 'package:dhm_system/theme/app_theme.dart';
import 'animated_login_page.dart';
import 'package:intl/intl.dart';

class AnimatedSignupPage extends StatefulWidget {
  const AnimatedSignupPage({super.key});

  @override
  State<AnimatedSignupPage> createState() => _AnimatedSignupPageState();
}

class _AnimatedSignupPageState extends State<AnimatedSignupPage> with SingleTickerProviderStateMixin {
  final AuthDBHandler authDBHandler = AuthDBHandler();
  final ActivityDBHandler activityDBHandler = ActivityDBHandler();

  final _formKey = GlobalKey<FormState>();
  final Map<String, String?> _formData = {
    'name': null,
    'email': null,
    'password': null,
    'role': null,
    'short_description': null,
    'phone': null,
    'address': null,
  };

  late AnimationController _animationController;
  late Animation<double> _animation;
  late Animation<double> _slideAnimation;
  late Animation<double> _opacityAnimation;

  bool _isLoading = false;
  bool _passwordVisible = false;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );

    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<double>(begin: 50, end: 0).animate(
      CurvedAnimation(parent: _animationController, curve: const Interval(0.2, 0.8, curve: Curves.easeInOut)),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: const Interval(0.4, 1.0, curve: Curves.easeInOut)),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      setState(() {
        _isLoading = true;
      });
      
      try {
        String formattedDate = DateFormat('MMM yyyy').format(DateTime.now());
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
          showCustomToast(context, "Signup successful. You can now log in.");
          
          // Navigate to login page with animation
          Navigator.pushReplacement(
            context,
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 500),
              pageBuilder: (_, __, ___) => const AnimatedLoginPage(),
              transitionsBuilder: (_, animation, __, child) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(-1.0, 0.0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
            ),
          );
        }
      } catch (e) {
        showCustomToast(context, 'Error during signup: $e');
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.secondaryColor, AppTheme.primaryColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          
          // Animated background elements
          Positioned(
            top: -100,
            left: -100,
            child: AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return Transform.scale(
                  scale: _animation.value,
                  child: Opacity(
                    opacity: _animation.value * 0.2,
                    child: Container(
                      width: 250,
                      height: 250,
                      decoration: BoxDecoration(
                        borderRadius: AppTheme.borderRadiusFull,
                        color: Colors.white,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          
          Positioned(
            bottom: -50,
            right: -50,
            child: AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return Transform.scale(
                  scale: _animation.value,
                  child: Opacity(
                    opacity: _animation.value * 0.3,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        borderRadius: AppTheme.borderRadiusFull,
                        color: Colors.white,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Main content
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo and title
                  AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(0, -50 * (1 - _animation.value)),
                        child: Opacity(
                          opacity: _opacityAnimation.value,
                          child: child,
                        ),
                      );
                    },
                    child: Column(
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: AppTheme.borderRadiusFull,
                            boxShadow: AppTheme.cardShadow,
                          ),
                          child: const Icon(
                            Icons.person_add,
                            size: 50,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Create Account',
                          style: AppTheme.textTheme.displayMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Join us today',
                          style: AppTheme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 40),

                  // Signup form
                  AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(0, _slideAnimation.value),
                        child: Opacity(
                          opacity: _opacityAnimation.value,
                          child: child,
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: AppTheme.borderRadiusL,
                        boxShadow: AppTheme.cardShadow,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Name field
                            TextFormField(
                              decoration: InputDecoration(
                                labelText: 'Full Name',
                                hintText: 'Enter your full name',
                                prefixIcon: const Icon(Icons.person, color: AppTheme.primaryColor),
                                border: OutlineInputBorder(
                                  borderRadius: AppTheme.borderRadiusM,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: AppTheme.borderRadiusM,
                                  borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
                                ),
                              ),
                              textInputAction: TextInputAction.next,
                              maxLength: 30,
                              validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter your name' : null,
                              onSaved: (v) => _formData['name'] = v?.trim(),
                              style: AppTheme.textTheme.bodyLarge,
                            ),
                            
                            const SizedBox(height: 16),

                            // Email field
                            TextFormField(
                              decoration: InputDecoration(
                                labelText: 'Email Address',
                                hintText: 'Enter your email',
                                prefixIcon: const Icon(Icons.email, color: AppTheme.primaryColor),
                                border: OutlineInputBorder(
                                  borderRadius: AppTheme.borderRadiusM,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: AppTheme.borderRadiusM,
                                  borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
                                ),
                              ),
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              maxLength: 40,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'Please enter your email';
                                final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                                return emailRegex.hasMatch(v.trim()) ? null : 'Please enter a valid email';
                              },
                              onSaved: (v) => _formData['email'] = v?.trim(),
                              style: AppTheme.textTheme.bodyLarge,
                            ),
                            
                            const SizedBox(height: 16),

                            // Password field
                            TextFormField(
                              decoration: InputDecoration(
                                labelText: 'Password',
                                hintText: 'Create a strong password',
                                prefixIcon: const Icon(Icons.lock, color: AppTheme.primaryColor),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _passwordVisible ? Icons.visibility : Icons.visibility_off,
                                    color: AppTheme.primaryColor,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _passwordVisible = !_passwordVisible;
                                    });
                                  },
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: AppTheme.borderRadiusM,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: AppTheme.borderRadiusM,
                                  borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
                                ),
                              ),
                              textInputAction: TextInputAction.next,
                              keyboardType: TextInputType.visiblePassword,
                              obscureText: !_passwordVisible,
                              maxLength: 30,
                              validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter a password' : null,
                              onSaved: (v) => _formData['password'] = v?.trim(),
                              style: AppTheme.textTheme.bodyLarge,
                            ),
                            
                            const SizedBox(height: 16),

                            // Role field
                            TextFormField(
                              decoration: InputDecoration(
                                labelText: 'Role/Position',
                                hintText: 'Your role in the organization',
                                prefixIcon: const Icon(Icons.work, color: AppTheme.primaryColor),
                                border: OutlineInputBorder(
                                  borderRadius: AppTheme.borderRadiusM,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: AppTheme.borderRadiusM,
                                  borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
                                ),
                              ),
                              keyboardType: TextInputType.text,
                              textInputAction: TextInputAction.next,
                              maxLength: 30,
                              validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter your role' : null,
                              onSaved: (v) => _formData['role'] = v?.trim(),
                              style: AppTheme.textTheme.bodyLarge,
                            ),
                            
                            const SizedBox(height: 16),

                            // Description field
                            TextFormField(
                              decoration: InputDecoration(
                                labelText: 'Short Description',
                                hintText: 'Tell us about yourself',
                                prefixIcon: const Icon(Icons.description, color: AppTheme.primaryColor),
                                border: OutlineInputBorder(
                                  borderRadius: AppTheme.borderRadiusM,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: AppTheme.borderRadiusM,
                                  borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
                                ),
                              ),
                              maxLines: 3,
                              maxLength: 200,
                              textInputAction: TextInputAction.next,
                              onSaved: (v) => _formData['short_description'] = v?.trim(),
                              style: AppTheme.textTheme.bodyLarge,
                            ),
                            
                            const SizedBox(height: 16),

                            // Phone field
                            TextFormField(
                              decoration: InputDecoration(
                                labelText: 'Phone Number',
                                hintText: 'Enter your phone number',
                                prefixIcon: const Icon(Icons.phone, color: AppTheme.primaryColor),
                                border: OutlineInputBorder(
                                  borderRadius: AppTheme.borderRadiusM,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: AppTheme.borderRadiusM,
                                  borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
                                ),
                              ),
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.next,
                              onSaved: (v) => _formData['phone'] = v?.trim(),
                              style: AppTheme.textTheme.bodyLarge,
                            ),
                            
                            const SizedBox(height: 16),

                            // Address field
                            TextFormField(
                              decoration: InputDecoration(
                                labelText: 'Address',
                                hintText: 'Your current address',
                                prefixIcon: const Icon(Icons.location_on, color: AppTheme.primaryColor),
                                border: OutlineInputBorder(
                                  borderRadius: AppTheme.borderRadiusM,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: AppTheme.borderRadiusM,
                                  borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
                                ),
                              ),
                              keyboardType: TextInputType.streetAddress,
                              textInputAction: TextInputAction.done,
                              maxLength: 100,
                              onSaved: (v) => _formData['address'] = v?.trim(),
                              style: AppTheme.textTheme.bodyLarge,
                            ),
                            
                            const SizedBox(height: 24),

                            // Signup button
                            AnimatedBuilder(
                              animation: _animationController,
                              builder: (context, child) {
                                return Transform.translate(
                                  offset: Offset(0, 20 * (1 - _animation.value)),
                                  child: Opacity(
                                    opacity: _animation.value,
                                    child: child,
                                  ),
                                );
                              },
                              child: SizedBox(
                                height: 50,
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _submitForm,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.primaryColor,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: AppTheme.borderRadiusM,
                                    ),
                                    elevation: 0,
                                    shadowColor: Colors.transparent,
                                  ),
                                  child: _isLoading
                                    ? const CircularProgressIndicator(color: Colors.white)
                                    : Text(
                                        'Create Account',
                                        style: AppTheme.textTheme.titleMedium?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            // Login link
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Already have an account? ',
                                  style: AppTheme.textTheme.bodyMedium,
                                ),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.pushReplacement(
                                      context,
                                      PageRouteBuilder(
                                        transitionDuration: const Duration(milliseconds: 500),
                                        pageBuilder: (_, __, ___) => const AnimatedLoginPage(),
                                        transitionsBuilder: (_, animation, __, child) {
                                          return FadeTransition(
                                            opacity: animation,
                                            child: SlideTransition(
                                              position: Tween<Offset>(
                                                begin: const Offset(1.0, 0.0),
                                                end: Offset.zero,
                                              ).animate(animation),
                                              child: child,
                                            ),
                                          );
                                        },
                                      ),
                                    );
                                  },
                                  child: Text(
                                    'Sign In',
                                    style: AppTheme.textTheme.bodyMedium?.copyWith(
                                      color: AppTheme.primaryColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}