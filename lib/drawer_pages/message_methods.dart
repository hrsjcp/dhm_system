import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:dhm_system/services/sms_functions.dart';
import '../database/ConfigureDB.dart';
import 'package:dhm_system/services/location_functions.dart';
import 'package:url_launcher/url_launcher.dart';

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
  bool lightWhatsApp = false;
  
  String whatsappInvalidMessage = "";
  String whatsappNumber = "";
  String whatsappMessage = "";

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
    sendAutomaticSMS('Manual');
  }

  void SendEmail() async {
    print("Email Cllicked");
  }

  void SendLocation() async {
    Position position = await GetCurrentLocation();
    print("Latitude: ${position.latitude}, Longitude: ${position.longitude}");
  }

  void SendWhatsApp() async {
    if(whatsappNumber.length < 10 || whatsappNumber.length > 10){
      setState(() {
        whatsappInvalidMessage = "Whatsapp number must be 10 digits only";
      });
      return;
    }
    if(whatsappMessage.length < 5){
      setState(() {
        whatsappInvalidMessage = "Whatsapp message must be at least 5 characters";
      });
      return;
    }
    setState(() {
      whatsappInvalidMessage = "";
    });
    _launchURL();
  }

  Future<void> _launchURL() async {
    final Uri url = Uri.parse(
      "https://wa.me/${whatsappNumber.trim()}?text=${Uri.encodeComponent(whatsappMessage.trim())}",
    );
    if (!await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    )) {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Message Methods")),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      child: OutlinedButton.icon(
                        onPressed: lightSMS ? SendSMS : null,
                        icon: const Icon(Icons.sms),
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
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
              ),
              if(lightLocation)
                Card(
                  margin: const EdgeInsets.only(top: 12, bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      "Location permission must be granted to use this feature.",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.red,
                      ),
                    ),
                  ),
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      child: OutlinedButton.icon(
                        onPressed: lightWhatsApp ? SendWhatsApp : null,
                        icon: const Icon(Icons.chat),
                        label: const Text('Send WhatsApp'),
                      ),
                    ),
                  ),
                  Switch(
                    // This bool value toggles the switch.
                    value: lightWhatsApp,
                    activeThumbColor: Colors.blue,
                    onChanged: (bool value) {
                      setState(() {
                        lightWhatsApp = value;
                      });
                    },
                  ),
                ],
              ),
              if(lightWhatsApp)
                Card(
                  margin: const EdgeInsets.only(top: 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: 10),
                        child: Text(
                          "WhatsApp Message Configuration",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Colors.green,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(
                          left: 10,
                          top: 15,
                          right: 10,
                        ),
                        child: TextField(
                          decoration: InputDecoration(
                            labelText: "WhatsApp Number",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(Radius.circular(20)),
                            ),
                          ),
                          style: TextStyle(height: 1),
                          // maxLength: 10,
                          onChanged: (value) => {whatsappNumber = value},
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(
                          left: 10,
                          top: 8,
                          right: 10,
                        ),
                        child: TextField(
                          decoration: InputDecoration(
                            labelText: "WA Message",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(Radius.circular(20)),
                            ),
                          ),
                          style: TextStyle(height: 1),
                          onChanged: (value) => {whatsappMessage = value},
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 10,
                              top: 4,
                              right: 10,
                              bottom: 10,
                            ),
                            child: OutlinedButton(
                              onPressed: () => SendWhatsApp(),
                              child: const Text('Send'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
