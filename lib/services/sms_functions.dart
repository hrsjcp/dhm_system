import 'package:dhm_system/database/ActivityDB.dart';
import 'package:dhm_system/database/ConfigureDB.dart';
import 'package:dhm_system/drawer_pages/configure_page.dart';
import 'package:dhm_system/services/activity_functions.dart';
import 'package:dhm_system/services/location_functions.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sms_sender/sms_sender.dart';
import 'package:dhm_system/services/CustomFlushBar.dart';

void sendSms(String number, String message) async {
  final Uri smsUri = Uri(
    scheme: 'sms',
    path: number,
    queryParameters: <String, String>{
      'body': message,
    },
  );

  if (await canLaunchUrl(smsUri)) {
    await launchUrl(smsUri);
  } else {
    print("Error launching SMS");
  }
}

void sendAutomaticSMS(String messageType) async {
  final ConfigureDBHandler configureDBHandler = ConfigureDBHandler();
  final ActivityDBHandler activityDBHandler = ActivityDBHandler();
  // Only applicable for Android (used to select SIM card if the device has dual SIM)
  List<Map<String, dynamic>> simCards = await SmsSender.getSimCards();
  List<Map<String, dynamic>> configurationData = await configureDBHandler.getAllData();
  if (configurationData.isEmpty || configurationData == []) {
    final context = ConfigurePage().createState().context;
    print("Contact details are not configured");
  } else {
    Position position = await GetCurrentLocation();

    String message =
        "Developer Testing Message.\nMy location: https://www.google.com/maps/search/?api=1&query=${position.latitude},${position.longitude}";

    configurationData.forEach((user) async {
      addActivityIntoDatabase("SMS Sent - $messageType", "$messageType SMS sent to ******${user['recipientNumber'].substring(6)}");
    
      await SmsSender.sendSms(
        phoneNumber: user['recipientNumber'],
        message: message,
        simSlot: simCards[0]['simSlot'],
      );
    });
  }
}