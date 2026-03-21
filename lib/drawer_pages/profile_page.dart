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
    List<Map<String, dynamic>> configureData =
        await configureDBHandler.getAllData();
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
    if (isEditing) {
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
    addActivityIntoDatabase(
        "Profile Update", "You have updated your profile information.");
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
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
              SizedBox(width: 12),
              Text(
                'Delete Account',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'This action cannot be undone. The following will be removed:',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 12),
              _buildWarningItem('All your configurations'),
              _buildWarningItem('All your saved contacts'),
              _buildWarningItem('Your account permanently'),
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text('Delete Forever'),
              onPressed: () async {
                Get.log("Account deletion process initiated.");
                Navigator.of(context).pop();
                removeUserData();
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildWarningItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(Icons.circle, size: 8, color: Colors.red.shade400),
          SizedBox(width: 8),
          Text(text, style: TextStyle(color: Colors.grey.shade700)),
        ],
      ),
    );
  }

  Future<void> _showLogoutConfirmationDialog() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.logout, color: Colors.orange, size: 28),
              SizedBox(width: 12),
              Text(
                'Logout',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Text('Are you sure you want to logout from your account?'),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text('Logout'),
              onPressed: () async {
                Navigator.of(context).pop();
                logoutUser();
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
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.save, color: Colors.blue, size: 28),
              SizedBox(width: 12),
              Text(
                'Update Profile',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Text('Do you want to save the changes to your profile?'),
          actions: <Widget>[
            TextButton(
              child: Text('Discard'),
              onPressed: () {
                Navigator.of(context).pop();
                loadInitialData();
                setState(() {
                  isEditing = false;
                });
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text('Save Changes'),
              onPressed: () async {
                Navigator.of(context).pop();
                updateUserProfile();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Modern Sliver App Bar with Profile Header
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      theme.primaryColor,
                      theme.primaryColor.withOpacity(0.7),
                      Colors.blue.shade400,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: 20),
                      // Profile Avatar with border
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white,
                            width: 4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 10,
                              offset: Offset(0, 5),
                            ),
                          ],
                        ),
                        child: CircleAvatar(
                          radius: 45,
                          backgroundImage: NetworkImage(
                              'https://i.pravatar.cc/150?img=3'),
                        ),
                      ),
                      SizedBox(height: 12),
                      // Name
                      Text(
                        userData['name'] ?? 'Guest User',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 4),
                      // Role Badge
                      Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          userData['role'] ?? 'No role specified',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              Obx(() => authController.isLoggedIn.value
                  ? Row(
                      children: [
                        IconButton(
                          icon: Icon(isEditing ? Icons.save : Icons.edit),
                          onPressed: editUser,
                          tooltip: isEditing ? 'Save' : 'Edit Profile',
                        ),
                        IconButton(
                          icon: Icon(Icons.logout),
                          onPressed: _showLogoutConfirmationDialog,
                          tooltip: 'Logout',
                        ),
                      ],
                    )
                  : IconButton(
                      icon: Icon(Icons.login),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => LoginPage()),
                        );
                      },
                      tooltip: 'Login',
                    )),
            ],
          ),

          // Profile Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // About Section
                  _buildSectionTitle('About', Icons.person_outline),
                  SizedBox(height: 8),
                  _buildAboutCard(),
                  SizedBox(height: 20),

                  // Contact Information Section
                  _buildSectionTitle('Contact Information', Icons.contact_mail),
                  SizedBox(height: 8),
                  _buildContactCard(),
                  SizedBox(height: 20),

                  // Account Details Section
                  _buildSectionTitle('Account Details', Icons.account_circle),
                  SizedBox(height: 8),
                  _buildAccountCard(),
                  SizedBox(height: 20),

                  // Configured Contacts Section
                  _buildSectionTitle('Configured Contacts', Icons.people),
                  SizedBox(height: 8),
                  _buildContactsListCard(),
                  SizedBox(height: 24),

                  // Delete Account Button
                  Obx(() => authController.isLoggedIn.value
                      ? _buildDeleteAccountButton()
                      : SizedBox.shrink()),
                  SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).primaryColor),
        SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).primaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildAboutCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: isEditing
            ? Column(
                children: [
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: 'Name',
                      hintText: 'Enter your name',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: Icon(Icons.person),
                    ),
                  ),
                  SizedBox(height: 12),
                  TextField(
                    controller: roleController,
                    decoration: InputDecoration(
                      labelText: 'Role',
                      hintText: 'Enter your role',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: Icon(Icons.work),
                    ),
                  ),
                  SizedBox(height: 12),
                  TextField(
                    controller: descriptionController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'About yourself',
                      hintText: 'Tell us something about yourself...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: Icon(Icons.description),
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.person, color: Colors.grey, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Name: ',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          userData['name'] ?? 'Not provided',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.work, color: Colors.grey, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Role: ',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          userData['role'] ?? 'Not provided',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.format_quote, color: Colors.grey, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'About: ',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          userData['short_description'] ??
                              'No description added yet. Tap edit to add one!',
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey.shade700,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildContactCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            _buildContactTile(
              icon: Icons.email_outlined,
              label: 'Email',
              value: userData['email'] ?? 'Not provided',
              controller: emailController,
              isEditable: false,
              iconColor: Colors.red.shade400,
            ),
            Divider(height: 1, indent: 16, endIndent: 16),
            _buildContactTile(
              icon: Icons.phone_outlined,
              label: 'Phone',
              value: userData['phone'] ?? 'Not provided',
              controller: phoneController,
              isEditable: true,
              keyboardType: TextInputType.number,
              iconColor: Colors.green.shade400,
            ),
            Divider(height: 1, indent: 16, endIndent: 16),
            _buildContactTile(
              icon: Icons.location_on_outlined,
              label: 'Address',
              value: userData['address'] ?? 'Not provided',
              controller: addressController,
              isEditable: true,
              iconColor: Colors.blue.shade400,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactTile({
    required IconData icon,
    required String label,
    required String value,
    required TextEditingController controller,
    required bool isEditable,
    TextInputType keyboardType = TextInputType.text,
    required Color iconColor,
  }) {
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: iconColor),
      ),
      title: isEditing
          ? TextField(
              controller: controller,
              keyboardType: keyboardType,
              enabled: isEditable,
              decoration: InputDecoration(
                labelText: label,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
            )
          : Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
      subtitle: isEditing
          ? null
          : Text(
              value,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
    );
  }

  Widget _buildAccountCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            ListTile(
              leading: Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.purple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.calendar_today, color: Colors.purple),
              ),
              title: Text(
                'Member Since',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              subtitle: Text(
                userData['created_at'] ?? 'Unknown',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Divider(height: 1, indent: 16, endIndent: 16),
            ListTile(
              leading: Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.teal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.verified_user, color: Colors.teal),
              ),
              title: Text(
                'Account Status',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              subtitle: Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      userData['status'] ?? 'Active',
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactsListCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: configurationData.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(24.0),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.people_outline,
                      size: 48,
                      color: Colors.grey.shade400,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'No configured contacts',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Add contacts from the Configure page',
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(vertical: 8),
              itemCount: configurationData.length,
              separatorBuilder: (context, index) => Divider(height: 1, indent: 70),
              itemBuilder: (context, index) {
                final item = configurationData[index];
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: CircleAvatar(
                    radius: 18,
                    backgroundColor:
                        Theme.of(context).primaryColor.withOpacity(0.1),
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  title: Text(
                    item['recipientName'] ?? 'Unknown',
                    style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
                  ),
                  subtitle: Text(
                    '******${item['recipientNumber'].substring(6) ?? ''}',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  trailing: Icon(
                    Icons.phone,
                    color: Colors.green.shade400,
                    size: 20,
                  ),
                );
              },
            ),
    );
  }

  Widget _buildDeleteAccountButton() {
    return Container(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _showDeleteConfirmationDialog,
        icon: Icon(Icons.delete_forever, color: Colors.red),
        label: Text(
          'Delete My Account',
          style: TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: 14),
          side: BorderSide(color: Colors.red.shade300),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}