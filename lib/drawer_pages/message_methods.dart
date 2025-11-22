import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:dhm_system/services/sms_functions.dart';
import '../database/ConfigureDB.dart';
import 'package:dhm_system/services/CustomFlushBar.dart';
import 'package:dhm_system/services/location_functions.dart';

class MessageMethodPage extends StatefulWidget {
  const MessageMethodPage({super.key});

  @override
  State<MessageMethodPage> createState() => _MessageMethodPageState();
}

class _MessageMethodPageState extends State<MessageMethodPage> {
  final configureDBHandler = ConfigureDBHandler();
  List<Map<String, dynamic>> configurationData = [];
  bool lightSMS = false;
  bool lightEmail = false;
  bool lightLocation = false;

  void loadInitialData() async {
    List<Map<String, dynamic>> configureData = await configureDBHandler
        .getAllData();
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

  void SendSMS() async {
    print("SMS Cllicked");
    if (configurationData.isEmpty || configurationData == []) {
      showCustomToast(context, "Contact details are not configured");
    } else {
      var firstUser = configurationData[0];
      print(firstUser);
      Position position = await GetCurrentLocation();
      String message =
          "Help Me.\nMy location: https://www.google.com/maps/search/?api=1&query=${position.latitude},${position.longitude}";
      
      sendAutomaticSMS(firstUser['recipientNumber'], message);
    }
  }

  void SendEmail() async {
    print("Email Cllicked");
  }

  void SendLocation() async {
    Position position = await GetCurrentLocation();
    print("Latitude: ${position.latitude}, Longitude: ${position.longitude}");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Message Methods")),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Row(
             mainAxisAlignment: MainAxisAlignment.center,
             children: [
               Expanded(
                 child: Padding(
                   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                   child: OutlinedButton.icon(
                     onPressed: lightSMS ? SendSMS : null,
                     icon: const Icon(Icons.message),
                     label: const Text('Send SMS'),
                   ),
                 ),
               ),
               Switch(
                 // This bool value toggles the switch.
                 value: lightSMS,
                 activeThumbColor: Colors.blue,
                 onChanged: (bool value) {
                   setState(() {
                     lightSMS = value;
                   });
                 },
               ),
             ],
            ),
            Row(
             mainAxisAlignment: MainAxisAlignment.center,
             children: [
               Expanded(
                 child: Padding(
                   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                   child: OutlinedButton.icon(
                     onPressed: lightEmail ? SendEmail : null,
                     icon: const Icon(Icons.email),
                     label: const Text('Send Email'),
                   ),
                 ),
               ),
               Switch(
                 // This bool value toggles the switch.
                 value: lightEmail,
                 activeThumbColor: Colors.blue,
                 onChanged: (bool value) {
                   setState(() {
                     lightEmail = value;
                   });
                 },
               ),
             ],
            ),
            Row(
             mainAxisAlignment: MainAxisAlignment.center,
             children: [
               Expanded(
                 child: Padding(
                   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                   child: OutlinedButton.icon(
                     onPressed: lightLocation ? SendLocation : null,
                     icon: const Icon(Icons.location_on),
                     label: const Text('Get Location'),
                   ),
                 ),
               ),
               Switch(
                 // This bool value toggles the switch.
                 value: lightLocation,
                 activeThumbColor: Colors.blue,
                 onChanged: (bool value) {
                   setState(() {
                     lightLocation = value;
                   });
                 },
               ),
             ],
            )
          ],
        ),
      ),
    );
  }
}
