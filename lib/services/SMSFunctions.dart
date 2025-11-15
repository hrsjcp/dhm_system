import 'package:url_launcher/url_launcher.dart';

void sendSms(String number, String message) async {
  final Uri smsUri = Uri(
    scheme: 'sms',
    path: number,
    queryParameters: <String, String>{
      'body': message,
    },
  );
  print("Launching SMS to $number with message: $message");
  print(smsUri.toString());

  try {
    if (await canLaunchUrl(smsUri)) {
      await launchUrl(smsUri);
      print("SMS launched successfully");
    } else {
      print("Cannot launch SMS - no SMS app available");
      // Fallback: try without query parameters
      final simpleSmsUri = Uri(scheme: 'sms', path: number);
      if (await canLaunchUrl(simpleSmsUri)) {
        await launchUrl(simpleSmsUri);
        print("SMS launched successfully (without body)");
      } else {
        print("Cannot launch SMS even without body");
      }
    }
  } catch (e) {
    print("Error launching SMS: $e");
  }
}
