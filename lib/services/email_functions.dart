import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'package:dhm_system/services/activity_functions.dart';

Future<void> sendEmail({
  required String recipientEmail,
  required String subject,
  required String body,
}) async {
  try {
    // Configure SMTP server - you can customize these settings
    // For Gmail, you MUST use an App Password (not your regular password)
    // Steps to get App Password:
    // 1. Go to https://myaccount.google.com/security
    // 2. Enable 2-Step Verification
    // 3. Go to https://myaccount.google.com/apppasswords
    // 4. Generate an App Password for "Mail"
    // 5. Use that 16-character password below
    final smtpServer = SmtpServer(
      'smtp.gmail.com',
      port: 587,
      username: 'hrsjp.111@gmail.com',
      password: 'wtzyzuredexfzqjz', // IMPORTANT: Use App Password, not regular password
      ignoreBadCertificate: false,
      allowInsecure: false,
    );

    // Create the email message
    final message = Message()
      ..from = Address('hrsjp.111@gmail.com', 'DHMS')
      ..recipients.add(recipientEmail)
      ..subject = subject
      ..text = body;

    // Send the email
    final sendReport = await send(message, smtpServer);
    
    addActivityIntoDatabase(
      "Email Sent - Manual",
      "Email sent to ${recipientEmail.substring(0, 3)}***@${recipientEmail.split('@')[1]}",
    );
    
    print('Message sent: ${sendReport.toString()}');
  } catch (e) {
    print("Error sending email: $e");
    
    // Provide helpful error messages
    if (e.toString().contains('Authentication Failed') || 
        e.toString().contains('Username and Password not accepted')) {
      throw Exception(
        "Gmail authentication failed!\n\n"
        "You MUST use an App Password (not your regular password).\n\n"
        "Steps to fix:\n"
        "1. Go to: https://myaccount.google.com/security\n"
        "2. Enable 2-Step Verification\n"
        "3. Go to: https://myaccount.google.com/apppasswords\n"
        "4. Select 'Mail' and generate password\n"
        "5. Copy the 16-character password\n"
        "6. Replace 'Shreya@..1801' in lib/services/email_functions.dart with the App Password"
      );
    } else if (e.toString().contains('Connection refused') || 
               e.toString().contains('Connection timed out')) {
      throw Exception("Connection to email server failed. Please check your internet connection.");
    } else {
      throw Exception("Failed to send email: ${e.toString()}");
    }
  }
}

Future<void> sendAutomaticEmail(String messageType) async {
  // This function can be used for automatic email sending similar to sendAutomaticSMS
  // Implementation can be added based on requirements
}