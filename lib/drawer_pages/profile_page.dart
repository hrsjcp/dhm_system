import '../database/ConfigureDB.dart';
import 'package:flutter/material.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {

  final configureDBHandler = ConfigureDBHandler();
  List<Map<String, dynamic>> configurationData = [];

  void loadInitialData() async {
    List<Map<String, dynamic>> configureData = await configureDBHandler.getAllData();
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
                    Text('HRSJP Developer', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      'Full Stack Developer',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: () {
                            print("Edit Clicked");
                          },
                          icon: const Icon(Icons.edit),
                          label: const Text('Edit'),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () {
                            print("Logout Clicked");
                          },
                          icon: const Icon(Icons.logout),
                          label: const Text('Logout'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          // Text('Aboutrox(height: 8),
          const Text(
            'This is a short bio or additional information about the user. You can display any profile details here.',
          ),
          const SizedBox(height: 13),
          Card(
            child: Column(
              children: const [
                ListTile(
                  leading: Icon(Icons.email),
                  title: Text('Email'),
                  subtitle: Text('hrsjp.developer@example.com'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.phone),
                  title: Text('Phone'),
                  subtitle: Text('+91 999 999 9999'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.location_on),
                  title: Text('Address'),
                  subtitle: Text('123 Main St, City, Country'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Card(
            child: Column(
              children: const [
                ListTile(
                  leading: Icon(Icons.calendar_today),
                  title: Text('Member since'),
                  subtitle: Text('Jan 1, 2020'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.lock),
                  title: Text('Account status'),
                  subtitle: Text('Active'),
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
          const SizedBox(height: 20),
          Text('About Me', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          const Text(
            'This is a short bio or additional information about the user. You can display any profile details here.',
          ),
        ],
      ),
    );
  }
}
