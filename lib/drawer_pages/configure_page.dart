import 'package:flutter/material.dart';
import '../database/ConfigureDB.dart';

class ConfigurePage extends StatefulWidget {
  const ConfigurePage({super.key});

  @override
  State<ConfigurePage> createState() => _ConfigurePageState();
}

class _ConfigurePageState extends State<ConfigurePage> {
  var recipientName = "";
  var recipientNumber = "";
  var dhMessageInterval = "";
  var reReminderInterval = "";

  final configureDBHandler = ConfigureDBHandler();

  void saveData() async {

    if (recipientName.isNotEmpty && recipientNumber.isNotEmpty && dhMessageInterval.isNotEmpty && reReminderInterval.isNotEmpty) {
      await configureDBHandler.insertData({
        'recipientName': recipientName,
        'recipientNumber': recipientNumber,
        'messageTime': dhMessageInterval,
        'messageRetime': reReminderInterval,
      });
      print("Data Saved Successfully");
    } else {
      print("Please fill all fields");
    }
  }

  void loadAllData() async {
    List<Map<String, dynamic>> configureData = await configureDBHandler.getAllData();
    print("Configure Data: $configureData");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Configuration"),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Configure Settings",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 10),
                Text(
                  "This is where you can configure your emergency contact.",
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 20),
                TextField(
                  decoration: InputDecoration(
                    labelText: "Recipient Name",
                    border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
                  ),
                  onChanged: (value) => { recipientName = value },
                ),
                SizedBox(height: 10),
                TextField(
                  decoration: InputDecoration(
                    labelText: "Recipient Number",
                    border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
                  ),
                  onChanged: (value) => { recipientNumber = value },
                ),
                SizedBox(height: 10),
                TextField(
                  decoration: InputDecoration(
                    labelText: "DH Message Time Interval (In hours)",
                    border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
                  ),
                  onChanged: (value) => { dhMessageInterval = value },
                ),
                SizedBox(height: 10),
                TextField(
                  decoration: InputDecoration(
                    labelText: "Re Reminder Time Interval (In minutes)",
                    border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
                  ),
                  onChanged: (value) => { reReminderInterval = value },
                ),
                SizedBox(height: 20),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      saveData();
                    },
                    icon: const Icon(Icons.build_outlined),
                    label: const Text('Configure'),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}