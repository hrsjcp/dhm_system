import 'dart:async';

import 'package:dhm_system/auth_pages/login_page.dart';
import 'package:dhm_system/auth_pages/signup_page.dart';
import 'package:dhm_system/controllers/AuthController.dart';
import 'package:dhm_system/database/AuthDB.dart';
import 'package:dhm_system/main.dart';
import 'package:dhm_system/services/AuthService.dart';
import 'package:dhm_system/services/CustomFlushBar.dart';
import 'package:dhm_system/services/activity_functions.dart';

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
  TextEditingController nameController = TextEditingController(text: "");
  TextEditingController roleController = TextEditingController(text: "");
  TextEditingController descriptionController = TextEditingController(text: "");
  TextEditingController emailController = TextEditingController(text: "");
  TextEditingController phoneController = TextEditingController(text: "");
  TextEditingController addressController = TextEditingController(text: "");

  void loadInitialData() async {
    List<Map<String, dynamic>> configureData = await configureDBHandler.getAllData();
    if (authController.isLoggedIn.value) {
      final allUsers = await authDBHandler.getAllData();
      setState(() {
        userData = allUsers.isNotEmpty ? allUsers[0] : <String, dynamic>{};
        nameController.text = userData['name'] ?? "";
        roleController.text = userData['role'] ?? "";
        descriptionController.text = userData['short_description'] ?? "";
        emailController.text = userData['email'] ?? "";
        phoneController.text = userData['phone'] ?? "";
        addressController.text = userData['address'] ?? "";
      });
    }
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
    if(isEditing) {
      _showSaveProfileConfirmationDialog();
      setState(() {
        isEditing = isEditing;
      });
    } else {
      setState(() {
        isEditing = !isEditing;
      });
    }
  }

  void logoutUser() async {
    authController.logout();
    setState(() {
      isEditing = false;
      userData = {};
      configurationData = [];
    });
    addActivityIntoDatabase("Logout", "You have logged out!");
    showCustomToast(context, "Logged out successfully.");
  }
  void updateUserProfile() async {
    
    Map<String, dynamic> updatedData = {
      'name': nameController.text,
      'role': roleController.text,
      'short_description': descriptionController.text,
      'email': emailController.text,
      'phone': phoneController.text,
      'address': addressController.text,
    };
    await authDBHandler.updateData(userData['id'], updatedData);

    showCustomToast(context, "User information updated successfully.");
    addActivityIntoDatabase("Profile Update", "You have updated your profile information.");
    loadInitialData();
    setState(() {
      isEditing = false;
    });
  }

  void removeUserData() async {
    removeUserAccountPermanently();
    setState(() {
      isEditing = false;
      userData = {};
      configurationData = [];
    });
    showCustomToast(context, "Your account has been removed permanently.");
    Timer(Duration(seconds: 2), () {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => MyHomePage(title: 'DHM System')),
        (route) => false,
      );
    });
  }

  Future<void> _showDeleteConfirmationDialog() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Account', style: TextStyle(color: Colors.red, fontSize: 18, fontWeight: FontWeight.bold),),
          content: const SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('* This will remove all of your configuration.'),
                Text('* Would you like to continue to remove your account permanently?'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Remove', style: TextStyle(color: Colors.red),),
              onPressed: () async {
                Get.log("Account deletion process initiated.");
                Navigator.of(context).pop();
                removeUserData();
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

  Future<void> _showLogoutConfirmationDialog() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Logout', style: TextStyle(color: Colors.red, fontSize: 18, fontWeight: FontWeight.bold),),
          content: const SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Are you sure you want to logout?'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Logout', style: TextStyle(color: Colors.red),),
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

  Future<void> _showSaveProfileConfirmationDialog() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Update Profile', style: TextStyle(color: Colors.blue, fontSize: 18, fontWeight: FontWeight.bold),),
          content: const SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Are you sure you want to update the details?'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Update', style: TextStyle(color: Colors.blue),),
              onPressed: () async {
                Navigator.of(context).pop();
                updateUserProfile();
              },
            ),
            TextButton(
              child: const Text('Close'),
              onPressed: () {
                Navigator.of(context).pop();
                loadInitialData();
                setState(() {
                  isEditing = false;
                });
              },
            ),
          ],
        );
      },
    );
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
                    isEditing ? TextField(decoration: InputDecoration(labelText: "Name"), controller: nameController) : Text(userData['name'] ?? 'Default User', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    isEditing ? TextField(decoration: InputDecoration(labelText: "Role"), controller: roleController,) : Text(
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
                                _showLogoutConfirmationDialog();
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
          isEditing ? TextField(decoration: InputDecoration(labelText: "Short Description"), controller: descriptionController,) : Text(userData['short_description'] ?? 'This is a default short description about the user. It can be updated later.',),
          const SizedBox(height: 13),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.email),
                  title: isEditing ? null : Text('Email'),
                  subtitle: isEditing ? TextField(decoration: InputDecoration(labelText: "Email"), controller: emailController, enabled: false,) : Text(userData['email'] ?? 'Email not available'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.phone),
                  title: isEditing ? null : Text('Phone'),
                  subtitle: isEditing ? TextField(decoration: InputDecoration(labelText: "Phone"), controller: phoneController, keyboardType: TextInputType.number,) : Text(userData['phone'] ?? 'Phone not available'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.location_on),
                  title: isEditing ? null : Text('Address'),
                  subtitle: isEditing ? TextField(decoration: InputDecoration(labelText: "Address"), controller: addressController,) : Text(userData['address'] ?? 'Address not available'),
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
                            final displayText = "${index+1}. ${item['recipientName'] ?? ''}: ******${item['recipientNumber'].substring(6) ?? ''}";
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
          SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _showDeleteConfirmationDialog,
                  child: Text('Delete My Account', style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),),
                ),
              )
              // Text(
              //   'DHMS System',
              //   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
              // ),
            ],
          ),
          SizedBox(height: 15),
        ],
      ),
    );
  }
}
