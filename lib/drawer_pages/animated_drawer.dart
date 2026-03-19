import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dhm_system/controllers/AuthController.dart';
import 'package:dhm_system/services/CustomFlushBar.dart';
import 'package:dhm_system/services/activity_functions.dart';
import 'package:dhm_system/theme/app_theme.dart';
import 'animated_profile_page.dart';
import 'animated_configure_page.dart';
import 'animated_activity_page.dart';
import 'animated_message_methods.dart';
import 'animated_screen_state_page.dart';
import 'animated_home_page.dart';

class AnimatedDrawer extends StatelessWidget {
  final int currentIndex;
  final Function(int) onNavigate;
  final GlobalKey<ScaffoldState> scaffoldKey;

  const AnimatedDrawer({
    super.key,
    required this.currentIndex,
    required this.onNavigate,
    required this.scaffoldKey,
  });

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();

    return Drawer(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: AppTheme.borderRadiusXL.topRight,
          bottomRight: AppTheme.borderRadiusXL.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          // Background gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryColor.withOpacity(0.1),
                  AppTheme.backgroundColor,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          
          // Animated background pattern
          Positioned(
            top: 0,
            right: -50,
            child: AnimatedBuilder(
              animation: DrawerAnimationController(),
              builder: (context, child) {
                return Transform.rotate(
                  angle: DrawerAnimationController().rotation.value,
                  child: Opacity(
                    opacity: DrawerAnimationController().opacity.value,
                    child: Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: AppTheme.borderRadiusFull,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Main content
          ListView(
            padding: EdgeInsets.zero,
            children: [
              // User header with animation
              AnimatedUserHeader(
                authController: authController,
              ),
              
              const SizedBox(height: 8),

              // Navigation items
              AnimatedNavigationItem(
                icon: Icons.home,
                title: 'Home',
                isSelected: currentIndex == 0,
                onTap: () {
                  onNavigate(0);
                  scaffoldKey.currentState?.closeDrawer();
                },
              ),
              
              AnimatedNavigationItem(
                icon: Icons.person,
                title: 'Profile',
                isSelected: currentIndex == 1,
                onTap: () {
                  if (authController.isLoggedIn.value) {
                    onNavigate(1);
                    scaffoldKey.currentState?.closeDrawer();
                  } else {
                    showCustomToast(context, "Please log in to access profile page.");
                  }
                },
              ),
              
              AnimatedNavigationItem(
                icon: Icons.settings,
                title: 'Configure',
                isSelected: currentIndex == 2,
                onTap: () {
                  if (authController.isLoggedIn.value) {
                    onNavigate(2);
                    scaffoldKey.currentState?.closeDrawer();
                  } else {
                    showCustomToast(context, "Please log in to access configuration settings.");
                  }
                },
              ),
              
              AnimatedNavigationItem(
                icon: Icons.local_activity,
                title: 'Activity',
                isSelected: currentIndex == 3,
                onTap: () {
                  if (authController.isLoggedIn.value) {
                    onNavigate(3);
                    scaffoldKey.currentState?.closeDrawer();
                  } else {
                    showCustomToast(context, "Please log in to access activity page.");
                  }
                },
              ),
              
              const Divider(height: 1, thickness: 1, indent: 16, endIndent: 16),
              
              AnimatedNavigationItem(
                icon: Icons.message,
                title: 'Message Methods',
                isSelected: currentIndex == 4,
                onTap: () {
                  if (authController.isLoggedIn.value) {
                    onNavigate(4);
                    scaffoldKey.currentState?.closeDrawer();
                  } else {
                    showCustomToast(context, "Please log in to access Message Methods page.");
                  }
                },
              ),
              
              AnimatedNavigationItem(
                icon: Icons.event_repeat,
                title: 'Screen State',
                isSelected: currentIndex == 5,
                onTap: () {
                  onNavigate(5);
                  scaffoldKey.currentState?.closeDrawer();
                },
              ),
              
              const Divider(height: 1, thickness: 1, indent: 16, endIndent: 16),

              // Auth buttons
              Obx(
                () => authController.isLoggedIn.value
                    ? SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: AnimatedButton(
                                text: 'Login',
                                color: AppTheme.primaryColor,
                                onTap: () {
                                  onNavigate(6); // Login page
                                  scaffoldKey.currentState?.closeDrawer();
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: AnimatedButton(
                                text: 'Sign Up',
                                color: AppTheme.secondaryColor,
                                onTap: () {
                                  onNavigate(7); // Signup page
                                  scaffoldKey.currentState?.closeDrawer();
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
              
              Obx(
                () => authController.isLoggedIn.value
                    ? AnimatedNavigationItem(
                        icon: Icons.logout,
                        title: 'Logout',
                        isSelected: false,
                        onTap: () {
                          _showLogoutConfirmationDialog(context);
                        },
                        color: AppTheme.errorColor,
                      )
                    : SizedBox.shrink(),
              ),
              
              const Spacer(),
              
              // Footer
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16),
                child: Align(
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Developed by ',
                        style: AppTheme.textTheme.bodySmall?.copyWith(color: AppTheme.textSecondaryColor),
                      ),
                      InkWell(
                        onTap: () {
                          showCustomToast(context, "HRSJP - Your trusted technology partner");
                        },
                        child: Text(
                          'HRSJP',
                          style: AppTheme.textTheme.bodySmall?.copyWith(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showLogoutConfirmationDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Logout',
            style: AppTheme.textTheme.headlineSmall?.copyWith(color: AppTheme.errorColor),
          ),
          content: const SingleChildScrollView(
            child: ListBody(
              children: <Widget>[Text('Are you sure you want to logout?')],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Logout', style: TextStyle(color: AppTheme.errorColor)),
              onPressed: () async {
                Navigator.of(context).pop();
                await LogoutUser();
                Get.find<AuthController>().logout();
                addActivityIntoDatabase("Logout", "You have logged out!");
                showCustomToast(context, "Logged out successfully.");
              },
            ),
            TextButton(
              child: const Text('Close'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}

class AnimatedUserHeader extends StatelessWidget {
  final AuthController authController;

  const AnimatedUserHeader({super.key, required this.authController});

  @override
  Widget build(BuildContext context) {
    return UserAccountsDrawerHeader(
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        boxShadow: AppTheme.cardShadow,
      ),
      accountName: Obx(
        () => AnimatedSwitcher(
          duration: AppTheme.mediumDuration,
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: animation,
                child: child,
              ),
            );
          },
          child: Text(
            authController.isLoggedIn.value
                ? authController.userName.value.isNotEmpty 
                    ? authController.userName.value 
                    : "User"
                : "Guest User",
            key: ValueKey(authController.userName.value),
            style: AppTheme.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      accountEmail: Obx(
        () => AnimatedSwitcher(
          duration: AppTheme.mediumDuration,
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(-0.1, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          child: Text(
            authController.isLoggedIn.value
                ? authController.userEmail.value.isNotEmpty 
                    ? authController.userEmail.value 
                    : "Email not available"
                : "Email not available",
            key: ValueKey(authController.userEmail.value),
            style: AppTheme.textTheme.bodyMedium?.copyWith(color: Colors.white70),
          ),
        ),
      ),
      currentAccountPicture: AnimatedBuilder(
        animation: DrawerAnimationController(),
        builder: (context, child) {
          return Transform.scale(
            scale: 1.0 + (DrawerAnimationController().scale.value * 0.1),
            child: child,
          );
        },
        child: CircleAvatar(
          backgroundColor: Colors.white,
          radius: 35,
          child: Icon(
            Icons.person,
            size: 40,
            color: AppTheme.primaryColor,
          ),
        ),
      ),
      otherAccountsPictures: [
        Obx(
          () => authController.isLoggedIn.value
              ? Container()
              : InkWell(
                  onTap: () {
                    showCustomToast(context, "Please login to access full features");
                  },
                  child: Icon(
                    Icons.lock_outline,
                    color: Colors.white70,
                    size: 24,
                  ),
                ),
        ),
      ],
    );
  }
}

class AnimatedNavigationItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? color;

  const AnimatedNavigationItem({
    super.key,
    required this.icon,
    required this.title,
    required this.isSelected,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: DrawerAnimationController(),
      builder: (context, child) {
        return ListTile(
          leading: AnimatedContainer(
            duration: AppTheme.shortDuration,
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.primaryColor.withOpacity(0.1) : Colors.transparent,
              borderRadius: AppTheme.borderRadiusM,
            ),
            padding: const EdgeInsets.all(8),
            child: Icon(
              icon,
              color: color ?? (isSelected ? AppTheme.primaryColor : AppTheme.textColor),
              size: 24,
            ),
          ),
          title: Text(
            title,
            style: AppTheme.textTheme.bodyMedium?.copyWith(
              color: color ?? (isSelected ? AppTheme.primaryColor : AppTheme.textColor),
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          trailing: isSelected
              ? AnimatedContainer(
                  duration: AppTheme.shortDuration,
                  width: 4,
                  height: 24,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius: AppTheme.borderRadiusS,
                  ),
                )
              : null,
          onTap: onTap,
          selected: isSelected,
          selectedColor: AppTheme.primaryColor,
          selectedTileColor: AppTheme.primaryColor.withOpacity(0.1),
        );
      },
    );
  }
}

class AnimatedButton extends StatelessWidget {
  final String text;
  final Color color;
  final VoidCallback onTap;

  const AnimatedButton({
    super.key,
    required this.text,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: DrawerAnimationController(),
      builder: (context, child) {
        return Transform.scale(
          scale: 1.0 + (DrawerAnimationController().buttonScale.value * 0.05),
          child: child,
        );
      },
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: AppTheme.borderRadiusM,
          ),
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        child: Text(
          text,
          style: AppTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class DrawerAnimationController extends GetxController with SingleGetTickerProviderMixin {
  late AnimationController controller;
  late Animation<double> rotation;
  late Animation<double> opacity;
  late Animation<double> scale;
  late Animation<double> buttonScale;

  @override
  void onInit() {
    super.onInit();
    controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    rotation = Tween<double>(begin: 0, end: 0.1).animate(
      CurvedAnimation(parent: controller, curve: Curves.easeInOut),
    );

    opacity = Tween<double>(begin: 0.3, end: 0.6).animate(
      CurvedAnimation(parent: controller, curve: Curves.easeInOut),
    );

    scale = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: controller, curve: Curves.easeInOut),
    );

    buttonScale = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: controller, curve: const Interval(0.5, 1.0, curve: Curves.easeInOut)),
    );

    controller.repeat(reverse: true);
  }

  @override
  void onClose() {
    controller.dispose();
    super.onClose();
  }
}