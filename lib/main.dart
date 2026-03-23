import 'package:dhm_system/auth_pages/login_page.dart';
import 'package:dhm_system/controllers/AuthController.dart';
import 'package:dhm_system/database/ActivityDB.dart';
import 'package:dhm_system/drawer_pages/message_methods.dart';
import 'package:dhm_system/drawer_pages/screen_state_page.dart';
import 'package:dhm_system/services/AuthService.dart';
import 'package:dhm_system/services/CustomFlushBar.dart';
import 'package:dhm_system/services/activity_functions.dart';
import 'package:dhm_system/widgets/chat_dialog.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'drawer_pages/activity_page.dart';
import 'drawer_pages/configure_page.dart';
import 'drawer_pages/profile_page.dart';
import 'auth_pages/signup_page.dart';
import 'package:get/get.dart';
import 'theme/app_theme.dart';
import 'theme/animated_splash_screen.dart';
import 'theme/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Get.put(AuthController(), permanent: true);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'DHM System',
            theme: themeProvider.currentTheme,
            home: AnimatedSplashScreen(
              nextScreen: const MyHomePage(title: 'DHM System'),
              duration: Duration(seconds: 2),
            ),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final AuthController authController = Get.find<AuthController>();
  final ActivityDBHandler activityDBHandler = ActivityDBHandler();
  int _counter = 0;
  int _selectedIndex = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  void navigateTo(BuildContext context, Widget page) {
    Navigator.pop(context);
    Navigator.push(context, MaterialPageRoute(builder: (context) => page));
  }

  void logoutUser() async {
    await LogoutUser();
    authController.logout();
    addActivityIntoDatabase("Logout", "You have logged out!");
    showCustomToast(context, "Logged out successfully.");
  }

  Future<void> _showLogoutConfirmationDialog() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Logout',
            style: TextStyle(
              color: Colors.red,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const SingleChildScrollView(
            child: ListBody(
              children: <Widget>[Text('Are you sure you want to logout?')],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Logout', style: TextStyle(color: Colors.red)),
              onPressed: () async {
                Navigator.of(context).pop();
                logoutUser();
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

  static const TextStyle optionStyle = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.bold,
  );
  static const List<Widget> _widgetOptions = <Widget>[
    Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Icon(Icons.home, size: 60, color: Colors.grey),
        SizedBox(height: 20),
        
      ],
    ),
    Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Icon(Icons.help, size: 60, color: Colors.grey),
        SizedBox(height: 10),
        Text(
          'Getting Started',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 8),
        Text(
          '1. Create an account or log in to access all features.\n2. Navigate through the drawer menu to explore different sections.\n3. Check Activity page to view your action history.',
          style: TextStyle(fontSize: 14, color: Colors.grey),
        ),
        SizedBox(height: 16),
        Text(
          'Features',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 8),
        Text(
          '• Profile: Manage your personal information\n• Configure: Adjust application settings\n• Activity: Track your activities and history\n• Message Methods: Access messaging options',
          style: TextStyle(fontSize: 14, color: Colors.grey),
        ),
        SizedBox(height: 16),
        Text(
          'FAQs',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 8),
        Text(
          'Q: How do I reset my password?\nA: Go to Profile settings and select Change Password.\n\nQ: How do I view my activity?\nA: Navigate to Activity from the drawer menu.',
          style: TextStyle(fontSize: 14, color: Colors.grey),
        ),
        SizedBox(height: 16),
        Text(
          'Support',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 8),
        Text(
          'For assistance, contact support@hrsjp.com or call +91 99786 31123',
          style: TextStyle(fontSize: 14, color: Colors.grey),
        ),
      ],
    ),
    Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Icon(Icons.info, size: 60, color: Colors.grey),
        SizedBox(height: 20),
        Text(
          'About DH Message System',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 16),
        Text(
          'Application',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Text(
          'DH Message System is a comprehensive messaging platform designed to streamline communication and activity tracking.',
          style: TextStyle(fontSize: 14, color: Colors.grey),
        ),
        SizedBox(height: 16),
        Text(
          'Parent Company',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Text('HRSJP', style: TextStyle(fontSize: 14, color: Colors.grey)),
        SizedBox(height: 16),
        Text(
          'Contact Details',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Text(
          'Email: support@hrsjp.com',
          style: TextStyle(fontSize: 14, color: Colors.grey),
        ),
        Text(
          'Phone: +91 99786 31123',
          style: TextStyle(fontSize: 14, color: Colors.grey),
        ),
        SizedBox(height: 16),
        Text(
          'Address',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Text(
          '123, Pragya Tower\nGift City, 378474\nGJ INDIA',
          style: TextStyle(fontSize: 14, color: Colors.grey),
        ),
        SizedBox(height: 16),
        Text(
          'Version 1.0.0',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    ),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
              child: _widgetOptions.elementAt(_selectedIndex),
            ),
          ],
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Obx(
              () => Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.deepPurple,
                      Colors.deepPurple.shade700,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Stack(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    if (authController.isLoggedIn.value) {
                                      Navigator.pop(context);
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => ProfilePage(),
                                        ),
                                      );
                                    }
                                  },
                                  child: CircleAvatar(
                                    radius: 35,
                                    backgroundColor: Colors.white,
                                    child: Icon(
                                      Icons.person,
                                      size: 40,
                                      color: Colors.deepPurple,
                                    ),
                                  ),
                                ),
                                if (authController.isLoggedIn.value)
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Container(
                                      width: 16,
                                      height: 16,
                                      decoration: BoxDecoration(
                                        color: Colors.green,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    authController.isLoggedIn.value
                                        ? (authController.userName.value.isNotEmpty
                                            ? authController.userName.value
                                            : "User")
                                        : "Guest User",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    authController.isLoggedIn.value
                                        ? (authController.userEmail.value.isNotEmpty
                                            ? authController.userEmail.value
                                            : "Email not available")
                                        : "Tap to login",
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.9),
                                      fontSize: 14,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            if (authController.isLoggedIn.value)
                              IconButton(
                                icon: Icon(
                                  Icons.logout,
                                  color: Colors.red,
                                  size: 20,
                                ),
                                onPressed: () {
                                  Navigator.pop(context);
                                  _showLogoutConfirmationDialog();
                                },
                              ),
                          ],
                        ),
                        if (!authController.isLoggedIn.value) ...[
                          SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => LoginPage(),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: Colors.deepPurple,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    padding: EdgeInsets.symmetric(vertical: 12),
                                  ),
                                  child: Text(
                                    "Login",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => SignupPage(),
                                      ),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    side: BorderSide(color: Colors.white),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    padding: EdgeInsets.symmetric(vertical: 12),
                                  ),
                                  child: Text(
                                    "Sign Up",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            ListTile(
              leading: Icon(Icons.person),
              title: Text("Profile"),
              onTap: () => {
                if (authController.isLoggedIn.value)
                  {navigateTo(context, ProfilePage())}
                else
                  {
                    showCustomToast(
                      context,
                      "Please log in to access profile page.",
                    ),
                  },
              },
            ),
            ListTile(
              leading: Icon(Icons.settings),
              title: Text("Configure"),
              onTap: () => {
                if (authController.isLoggedIn.value)
                  {navigateTo(context, ConfigurePage())}
                else
                  {
                    showCustomToast(
                      context,
                      "Please log in to access configuration settings.",
                    ),
                  },
              },
            ),
            ListTile(
              leading: Icon(Icons.local_activity),
              title: Text("Activity"),
              onTap: () => {
                if (authController.isLoggedIn.value)
                  {navigateTo(context, ActivityPage())}
                else
                  {
                    showCustomToast(
                      context,
                      "Please log in to access activity page.",
                    ),
                  },
              },
            ),
            Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        themeProvider.isDarkMode ? Icons.nightlight_round : Icons.wb_sunny,
                        color: themeProvider.isDarkMode ? Colors.yellow : Colors.orange,
                      ),
                      SizedBox(width: 12),
                      Text(
                        "Dark Mode",
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                  Switch(
                    value: themeProvider.isDarkMode,
                    onChanged: (bool value) {
                      themeProvider.toggleTheme();
                    },
                    activeColor: Colors.yellow,
                    inactiveThumbColor: Colors.grey,
                    activeTrackColor: Colors.yellow.withOpacity(0.5),
                    inactiveTrackColor: Colors.grey.withOpacity(0.5),
                  ),
                ],
              ),
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.message),
              title: Text("Message Methods"),
              onTap: () => {
                if (authController.isLoggedIn.value)
                  {navigateTo(context, MessageMethodPage())}
                else
                  {
                    showCustomToast(
                      context,
                      "Please log in to access Message Methods page.",
                    ),
                  },
              },
            ),
            ListTile(
              leading: Icon(Icons.event_repeat),
              title: Text("Screen State Settings"),
              onTap: () => {
                if (authController.isLoggedIn.value)
                  {navigateTo(context, ScreenStatePage()),}
                else
                  {
                    showCustomToast(
                      context,
                      "Please log in to access Screen State Settings page.",
                    ),
                  },
              },
            ),
            Divider(),
            // Obx(
            //   () => authController.isLoggedIn.value
            //       ? SizedBox.shrink()
            //       : Row(
            //           mainAxisAlignment: MainAxisAlignment.center,
            //           children: [
            //             Expanded(
            //               child: InkWell(
            //                 onTap: () => {navigateTo(context, LoginPage())},
            //                 child: Padding(
            //                   padding: const EdgeInsets.all(8.0),
            //                   child: Text(
            //                     "Login",
            //                     textAlign: TextAlign.center,
            //                     style: TextStyle(
            //                       fontSize: 17,
            //                       fontWeight: FontWeight.w600,
            //                     ),
            //                   ),
            //                 ),
            //               ),
            //             ),
            //             Expanded(
            //               child: InkWell(
            //                 onTap: () => {navigateTo(context, SignupPage())},
            //                 child: Padding(
            //                   padding: const EdgeInsets.all(8.0),
            //                   child: Text(
            //                     "Sign up",
            //                     textAlign: TextAlign.center,
            //                     style: TextStyle(
            //                       fontSize: 17,
            //                       fontWeight: FontWeight.w600,
            //                     ),
            //                   ),
            //                 ),
            //               ),
            //             ),
            //           ],
            //         ),
            // ),
            // Obx(
            //   () => authController.isLoggedIn.value
            //       ? ListTile(
            //           leading: Icon(Icons.logout),
            //           // tileColor: Colors.red,
            //           title: Text("Logout"),
            //           onTap: () => {_showLogoutConfirmationDialog()},
            //         )
            //       : SizedBox.shrink(),
            // ),
            // Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Align(
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Developed by ',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    InkWell(
                      onTap: () async {
                        print("HRSJP tapped");
                      },
                      child: Text(
                        'HRSJP',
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
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.help), label: 'Help'),
          BottomNavigationBarItem(icon: Icon(Icons.info), label: 'About'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.deepPurple,
        onTap: _onItemTapped,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return const ChatDialog();
            },
          );
        },
        tooltip: 'AI Assistant',
        child: const Icon(Icons.auto_awesome),
      ),
    );
  }
}
