import 'package:dhm_system/auth_pages/login_page.dart';
import 'package:dhm_system/controllers/AuthController.dart';
import 'package:dhm_system/database/AuthDB.dart';
import 'package:dhm_system/services/CustomFlushBar.dart';

import '../database/ConfigureDB.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {

  final configureDBHandler = ConfigureDBHandler();
  final authDBHandler = AuthDBHandler();
  final AuthController authController = Get.find<AuthController>();
  List<Map<String, dynamic>> configurationData = [];
  Map<String, dynamic> userData = {};
  bool isEditing = false;

  void loadInitialData() async {
    List<Map<String, dynamic>> configureData = await configureDBHandler.getAllData();
    if (authController.isLoggedIn.value) {
      final allUsers = await authDBHandler.getAllData();
      userData = allUsers.isNotEmpty ? allUsers[0] : <String, dynamic>{};
      print("User Data: $userData");
    }
    print("Configuration Data: $configureData");
    if (configureData.isNotEmpty) {
      setState(() {
        configurationData = configureData;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    loadInitialData();
  }

  void editUser() {
    setState(() {
      isEditing = !isEditing;
    });
  }

  void logoutUser() async {
    authController.logout();
    setState(() {
      isEditing = false;
      userData = {};
      configurationData = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 40,
                backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=3'),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    isEditing ? TextField(decoration: InputDecoration(labelText: "Name"),) : Text(userData['name'] ?? 'Default User', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    isEditing ? TextField(decoration: InputDecoration(labelText: "Role"),) : Text(
                      userData['role'] ?? 'No role specified',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                    ),
                    const SizedBox(height: 12),
                    Obx(() => Row(
                        children: [
                          if(authController.isLoggedIn.value)
                            OutlinedButton.icon(
                              onPressed: () {
                                editUser();
                              },
                              icon: isEditing ? Icon(Icons.save) : Icon(Icons.edit),
                              label: isEditing ? Text("Save") : Text('Edit'),
                            ),
                          if(authController.isLoggedIn.value)
                            const SizedBox(width: 8),
                          if(authController.isLoggedIn.value)
                            OutlinedButton.icon(
                              onPressed: () {
                                logoutUser();
                                showCustomToast(context, "Logged out successfully.");
                              },
                              icon: const Icon(Icons.logout),
                              label: const Text('Logout'),
                            ),
                          if(!authController.isLoggedIn.value)
                            OutlinedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => LoginPage()),
                                );
                              },
                              icon: const Icon(Icons.login),
                              label: const Text('Login'),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          // Text('Aboutrox(height: 8),
          isEditing ? TextField(decoration: InputDecoration(labelText: "Short Description"),) : Text(userData['short_description'] ?? 'This is a default short description about the user. It can be updated later.',),
          const SizedBox(height: 13),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.email),
                  title: isEditing ? null : Text('Email'),
                  subtitle: isEditing ? TextField(decoration: InputDecoration(labelText: "Email"),) : Text(userData['email'] ?? 'Email not available'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.phone),
                  title: isEditing ? null : Text('Phone'),
                  subtitle: isEditing ? TextField(decoration: InputDecoration(labelText: "Phone"),) : Text(userData['phone'] ?? 'Phone not available'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.location_on),
                  title: isEditing ? null : Text('Address'),
                  subtitle: isEditing ? TextField(decoration: InputDecoration(labelText: "Address"),) : Text(userData['address'] ?? 'Address not available'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.calendar_today),
                  title: Text('Member since'),
                  subtitle: Text(userData['created_at'] ?? 'MMM YYYY'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.lock),
                  title: Text('Account status'),
                  subtitle: Text(userData['status'] ?? 'Unknown'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.people),
                  title: const Text('Configured Contacts'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (configurationData.isEmpty)
                        const Text('No configured contacts')
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: configurationData.length,
                          itemBuilder: (context, index) {
                            final item = configurationData[index];
                            final displayText = "Name: ${item['recipientName'] ?? ''}, Contact: ${item['recipientNumber'] ?? ''}";
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4.0),
                              child: Text(displayText),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
