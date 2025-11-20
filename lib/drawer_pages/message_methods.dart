import 'package:flutter/material.dart';
import 'package:dhm_system/services/sms_functions.dart';
import '../database/ConfigureDB.dart';
import 'package:dhm_system/services/CustomFlushBar.dart';

class MessageMethodPage extends StatefulWidget {
  const MessageMethodPage({super.key});

  @override
  State<MessageMethodPage> createState() => _MessageMethodPageState();
}

class _MessageMethodPageState extends State<MessageMethodPage> {

  final configureDBHandler = ConfigureDBHandler();
  List<Map<String, dynamic>> configurationData = [];
  
  void loadInitialData() async {
    List<Map<String, dynamic>> configureData = await configureDBHandler.getAllData();
    if (configureData.isNotEmpty || configureData != []) {
      setState(() {
        configurationData = configureData;
      });
    } else {
      setState(() {
        configurationData = [];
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
        title: Text("Message Methods"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            OutlinedButton.icon(
              onPressed: () {
                print("SMS Cllicked");
                if(configurationData.isEmpty || configurationData == []) {
                  showCustomToast(context, "Contact details are not configured");
                } else {
                  var firstUser = configurationData[0];
                  print(firstUser);
                  const message = "I am in trouble. Please help me. My location is: ";
                  sendAutomaticSMS(firstUser['recipientNumber'], message);
                }
              },
              icon: const Icon(Icons.message),
              label: const Text('Send SMS'),
            ),
          ],
        ),
      ),
    );
  }
}
