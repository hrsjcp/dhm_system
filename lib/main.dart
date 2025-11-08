import 'package:dhm_system/auth_pages/login_page.dart';
import 'package:flutter/material.dart';
import 'drawer_pages/activity_page.dart';
import 'drawer_pages/configure_page.dart';
import 'drawer_pages/profile_page.dart';
import 'auth_pages/signup_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DH Message',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'DH Message System'),
      // debugShowCheckedModeBanner: false,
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
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  void navigateTo(BuildContext context, Widget page) {
    Navigator.pop(context);
    Navigator.push(context, MaterialPageRoute(builder: (context) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
              child: Text(
                'Use this app to send messages to your saved contacts if you do not open your phone within the specified time. Configure contacts and timeout in settings.',
                textAlign: TextAlign.center,
              ),
            ),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: BoxDecoration(color: Colors.deepPurple),
              accountName: Text("HRS User"),
              accountEmail: Text("hrs@gmail.com"),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, size: 40, color: Colors.deepPurple),
              ),
            ),
            ListTile(
              leading: Icon(Icons.person),
              title: Text("Profile"),
              onTap: () => navigateTo(context, ProfilePage()),
            ),
            ListTile(
              leading: Icon(Icons.settings),
              title: Text("Configure"),
              onTap: () => navigateTo(context, ConfigurePage()),
            ),
            ListTile(
              leading: Icon(Icons.local_activity),
              title: Text("Activity"),
              onTap: () => navigateTo(context, ActivityPage()),
            ),
            Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                    child: MaterialButton(
                      onPressed: () => { navigateTo(context, LoginPage()) },
                      color: const Color.fromARGB(255, 76, 76, 242),
                      child: Text(
                        "Login",
                        textAlign: TextAlign.center,
                      ),
                    ),
                ),
                Expanded(
                    child: MaterialButton(
                      onPressed: () => { navigateTo(context, SignupPage()) },
                      color: const Color.fromARGB(255, 57, 136, 82),
                      child: Text(
                        "Signup",
                        textAlign: TextAlign.center,
                      ),
                    ),
                ),
              ],
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.logout),
              // tileColor: Colors.red,
              title: Text("Logout"),
              onTap: () => {print("Logout Clicket 1111")},
            ),
            Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                    child: Text("Powered by HRSJP")
                ),
              ],
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
