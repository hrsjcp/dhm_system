import 'package:dhm_system/database/ConfigureDB.dart';
import 'package:dhm_system/services/activity_functions.dart';
import 'package:dhm_system/services/location_functions.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sms_sender/sms_sender.dart';

void sendSms(String number, String message) async {
  try {
    // Get available SIM cards
    List<Map<String, dynamic>> simCards = await SmsSender.getSimCards();

    // Check if simCards is not empty before accessing
    if (simCards.isEmpty) {
      print('No SIM cards found. Cannot send SMS.');
      return;
    }

    int? simSlot;
    if (simCards[0].containsKey('simSlot')) {
      simSlot = simCards[0]['simSlot'];
    }

    await SmsSender.sendSms(
      phoneNumber: number,
      message: message,
      simSlot: simSlot ?? 0,
    );
    
    final startIndex = number.length > 6 ? 6 : number.length;
    addActivityIntoDatabase("SMS Sent - Manual", "SMS sent to ******${number.substring(startIndex)}");
  } catch (e) {
    print('Error sending SMS: $e');
  }
}

void sendAutomaticSMS(String messageType) async {
  try {
    final ConfigureDBHandler configureDBHandler = ConfigureDBHandler();
    // Only applicable for Android (used to select SIM card if the device has dual SIM)
    List<Map<String, dynamic>> simCards = await SmsSender.getSimCards();
    List<Map<String, dynamic>> configurationData = await configureDBHandler.getAllData();
    
    if (configurationData.isEmpty) {
      print("Contact details are not configured");
      return;
    }

    // Check if simCards is not empty before accessing
    if (simCards.isEmpty) {
      print('No SIM cards found. Cannot send SMS.');
      return;
    }

    int? simSlot;
    if (simCards[0].containsKey('simSlot')) {
      simSlot = simCards[0]['simSlot'];
    }

    Position position;
    try {
      position = await GetCurrentLocation();
    } catch (locError) {
      print('Error getting location: $locError');
      // Use a default location message if location fails
      position = Position(
        latitude: 0.0,
        longitude: 0.0,
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0,
        altitudeAccuracy: 0,
        heading: 0,
        headingAccuracy: 0,
        speed: 0,
        speedAccuracy: 0,
      );
    }

    String message =
        "Developer Testing Message.\nMy location: https://www.google.com/maps/search/?api=1&query=${position.latitude},${position.longitude}";

    for (var user in configurationData) {
      try {
        final recipientNumber = user['recipientNumber'] as String;
        final startIndex = recipientNumber.length > 6 ? 6 : recipientNumber.length;
        addActivityIntoDatabase("SMS Sent - $messageType", "$messageType SMS sent to ******${recipientNumber.substring(startIndex)}");
      
        await SmsSender.sendSms(
          phoneNumber: recipientNumber,
          message: message,
          simSlot: simSlot ?? 0,
        );
      } catch (e) {
        print('Error sending SMS to user: $e');
      }
    }
  } catch (e) {
    print('Error in sendAutomaticSMS: $e');
  }
}
