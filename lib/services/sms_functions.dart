import 'package:url_launcher/url_launcher.dart';
import 'package:sms_sender/sms_sender.dart';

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

void sendAutomaticSMS(String phoneNumber, String message) async {
  print(phoneNumber);
  print(message);
  // Only applicable for Android (used to select SIM card if the device has dual SIM)
  List<Map<String, dynamic>> simCards = await SmsSender.getSimCards();

  await SmsSender.sendSms(
    phoneNumber: phoneNumber,
    message: message,
    simSlot: simCards[0]['simSlot'],
  );
}