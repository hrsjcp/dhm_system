import 'package:dhm_system/database/ActivityDB.dart';
import 'package:dhm_system/services/activity_functions.dart';
import 'package:flutter/material.dart';
import '../database/ConfigureDB.dart';
import 'package:dhm_system/services/CustomFlushBar.dart';

class ConfigurePage extends StatefulWidget {
  const ConfigurePage({super.key});

  @override
  State<ConfigurePage> createState() => _ConfigurePageState();
}

class _ConfigurePageState extends State<ConfigurePage> {

  final ConfigureDBHandler configureDBHandler = ConfigureDBHandler();
  final ActivityDBHandler activityDBHandler = ActivityDBHandler();
  
  var recipientName = "";
  var recipientNumber = "";
  var dhMessageInterval = "";
  var reReminderInterval = "";
  var isFieldEnabled = true;
  bool isExpanded = false;
  List<Map<String, dynamic>> configurationData = [];

  void loadInitialData() async {
    List<Map<String, dynamic>> configureData = await configureDBHandler.getAllData();
    if (configureData.isNotEmpty || configureData != []) {
      setState(() {
        configurationData = configureData;
        if (configurationData.length >= 3) {
          isFieldEnabled = false;
        } else {
          isFieldEnabled = true;
        }
      });
    } else {
      setState(() {
        configurationData = [];
        isFieldEnabled = true;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    loadInitialData();
  }

  void saveData() async {
    if (recipientName.isNotEmpty && recipientNumber.isNotEmpty && dhMessageInterval.isNotEmpty && reReminderInterval.isNotEmpty) {
      await configureDBHandler.insertData({
        'recipientName': recipientName,
        'recipientNumber': recipientNumber,
        'messageTime': dhMessageInterval,
        'messageRetime': reReminderInterval,
      });
      addActivityIntoDatabase("Contact Added", "******${recipientNumber.substring(6)} has been added as contact");
      loadInitialData();
      showCustomToast(context, 'Configuration saved successfully.');
    } else {
      showCustomToast(context, 'Please fill all fields.');
    }
  }

  void deleteContact(int id, String recipientNumber) async {
    await configureDBHandler.deleteData(id);
    addActivityIntoDatabase("Contact Removed", "******${recipientNumber.substring(6)} has been removed as contact");
    loadInitialData();
  }

  Future<void> _showDeleteContactDialog(int id, String recipientNumber) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Contact', style: TextStyle(color: Colors.red, fontSize: 18, fontWeight: FontWeight.bold),),
          content: const SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Are you sure you want to remove this contact?'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Remove', style: TextStyle(color: Colors.red),),
              onPressed: () async {
                Navigator.of(context).pop();
                deleteContact(id, recipientNumber);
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
                if (configurationData.length >= 3)
                  Text("Maximum Contact Limit Exceeded", style: TextStyle(color: Colors.red, fontSize: 16, fontWeight: FontWeight.w600),),
                  SizedBox(height: 10),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      isExpanded = !isExpanded;
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color.fromARGB(255, 124, 124, 124)),
                    ),
                    padding: EdgeInsets.all(10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Configured Contacts - ${configurationData.length}",
                          style: TextStyle(color: const Color.fromARGB(255, 124, 124, 124), fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Icon(
                          isExpanded ? Icons.expand_less : Icons.expand_more,
                          color: const Color.fromARGB(255, 124, 124, 124),
                        ),
                      ],
                    ),
                  ),
                ),

                if (isExpanded)
                  Container(
                    margin: EdgeInsets.symmetric(vertical: 10),
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                    ),
                    child: Column(
                      children: [
                        if (configurationData.isEmpty || configurationData == [])
                          Text('No configured contacts')
                        else
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: configurationData.length,
                            itemBuilder: (context, index) {
                              final item = configurationData[index];
                              final displayText = "${item['recipientName'] ?? ''}: ${item['recipientNumber'] ?? ''}";
                              return ListTile(
                                title: Text(displayText),
                                
                                contentPadding: EdgeInsets.all(0),
                                trailing: IconButton(onPressed: () => _showDeleteContactDialog(item['id'], item['recipientNumber']), icon: Icon(Icons.delete, color: Colors.red,) ),
                              );
                            },
                          ),
                      ]
                    ),
                  ),
                if(!isExpanded)
                  SizedBox(height: 10),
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
                  enabled: isFieldEnabled,
                  decoration: InputDecoration(
                    labelText: "Recipient Name",
                    border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
                  ),
                  onChanged: (value) => { recipientName = value },
                ),
                SizedBox(height: 10),
                TextField(
                  enabled: isFieldEnabled,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Recipient Number",
                    border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
                  ),
                  onChanged: (value) => { recipientNumber = value },
                ),
                SizedBox(height: 10),
                TextField(
                  enabled: isFieldEnabled,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "DH Message Time Interval (In hours)",
                    border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
                  ),
                  onChanged: (value) => { dhMessageInterval = value },
                ),
                SizedBox(height: 10),
                TextField(
                  enabled: isFieldEnabled,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Re Reminder Time Interval (In minutes)",
                    border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
                  ),
                  onChanged: (value) => { reReminderInterval = value },
                ),
                SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                    onPressed: isFieldEnabled ? saveData : null,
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