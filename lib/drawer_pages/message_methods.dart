import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:dhm_system/services/sms_functions.dart';
import '../database/ConfigureDB.dart';
import 'package:dhm_system/services/location_functions.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:dhm_system/services/email_functions.dart';

class MessageMethodPage extends StatefulWidget {
  const MessageMethodPage({super.key});

  @override
  State<MessageMethodPage> createState() => _MessageMethodPageState();
}

class _MessageMethodPageState extends State<MessageMethodPage>
    with SingleTickerProviderStateMixin {
  final configureDBHandler = ConfigureDBHandler();
  List<Map<String, dynamic>> configurationData = [];
  bool lightSMS = false;
  bool lightEmail = false;
  bool lightLocation = false;
  bool lightWhatsApp = false;

  String whatsappInvalidMessage = "";
  String whatsappNumber = "";
  String whatsappMessage = "";

  String smsInvalidMessage = "";
  String smsNumber = "";
  String smsMessage = "";

  String locationMessage = "";
  bool isLocationGranted = false;

  String emailInvalidMessage = "";
  String emailAddress = "";
  String emailSubject = "";
  String emailContent = "";

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  void loadInitialData() async {
    List<Map<String, dynamic>> configureData =
        await configureDBHandler.getAllData();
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
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void SendSMS() async {
    if (smsNumber.length != 10) {
      setState(() {
        smsInvalidMessage = "Contact number must be 10 digits only";
      });
      return;
    }
    if (smsMessage.length < 5) {
      setState(() {
        smsInvalidMessage = "Message must be at least 5 characters";
      });
      return;
    }
    setState(() {
      smsInvalidMessage = "";
    });
    sendSms(smsNumber.trim(), smsMessage.trim());
  }

  void SendEmail() async {
    if (!emailAddress.contains('@') || !emailAddress.contains('.')) {
      setState(() {
        emailInvalidMessage = "Please enter a valid email address";
      });
      return;
    }
    if (emailSubject.length < 3) {
      setState(() {
        emailInvalidMessage = "Subject must be at least 3 characters";
      });
      return;
    }
    if (emailContent.length < 5) {
      setState(() {
        emailInvalidMessage = "Content must be at least 5 characters";
      });
      return;
    }
    setState(() {
      emailInvalidMessage = "";
    });
    try {
      await sendEmail(
        recipientEmail: emailAddress.trim(),
        subject: emailSubject.trim(),
        body: emailContent.trim(),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Email sent successfully!"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() {
        emailInvalidMessage = "Failed to send email: ${e.toString()}";
      });
    }
  }

  void SendLocation() async {
    try {
      Position position = await GetCurrentLocation();
      setState(() {
        isLocationGranted = true;
        locationMessage =
            "Latitude: ${position.latitude.toStringAsFixed(6)}\nLongitude: ${position.longitude.toStringAsFixed(6)}";
      });
    } catch (e) {
      setState(() {
        isLocationGranted = false;
        locationMessage = "Location permission must be granted to use this feature.";
      });
    }
  }

  void SendWhatsApp() async {
    if (whatsappNumber.length < 10 || whatsappNumber.length > 10) {
      setState(() {
        whatsappInvalidMessage = "WhatsApp number must be 10 digits only";
      });
      return;
    }
    if (whatsappMessage.length < 5) {
      setState(() {
        whatsappInvalidMessage =
            "WhatsApp message must be at least 5 characters";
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

  bool _isWhatsAppInputValid() {
    return whatsappNumber.length == 10 && whatsappMessage.length >= 5;
  }

  bool _isSMSInputValid() {
    return smsNumber.length == 10 && smsMessage.length >= 5;
  }

  bool _isEmailInputValid() {
    return emailAddress.contains('@') &&
        emailAddress.contains('.') &&
        emailSubject.length >= 3 &&
        emailContent.length >= 5;
  }

  Widget _buildMessageCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required bool isEnabled,
    required ValueChanged<bool> onToggle,
    required VoidCallback? onAction,
    required String actionLabel,
    Widget? expandedContent,
  }) {
    return Card(
      elevation: isEnabled ? 4 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isEnabled ? iconColor.withOpacity(0.5) : Colors.grey.shade300,
          width: 1.5,
        ),
      ),
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: isEnabled ? iconColor.withOpacity(0.05) : Colors.white,
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isEnabled
                          ? iconColor.withOpacity(0.15)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      color: isEnabled ? iconColor : Colors.grey,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: isEnabled ? Colors.black87 : Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 13,
                            color: isEnabled ? Colors.black54 : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch.adaptive(
                    value: isEnabled,
                    activeColor: iconColor,
                    onChanged: onToggle,
                  ),
                ],
              ),
            ),
            if (isEnabled) ...[
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: onAction,
                        icon: Icon(icon, size: 20),
                        label: Text(actionLabel),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: iconColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                      ),
                    ),
                    if (expandedContent != null) ...[
                      const SizedBox(height: 12),
                      expandedContent,
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLocationContent() {
    if (locationMessage.isEmpty) {
      return _buildLocationWarning();
    }

    if (isLocationGranted) {
      return Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.green.shade200),
        ),
        child: Row(
          children: [
            Icon(Icons.check_circle_outline,
                color: Colors.green.shade700, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Current Location",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.green.shade800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    locationMessage,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.green.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    } else {
      return _buildLocationWarning();
    }
  }

  Widget _buildLocationWarning() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.orange.shade700, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              "Location permission must be granted to use this feature.",
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.orange.shade800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSMSForm() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.settings, color: Colors.blue.shade700, size: 20),
              const SizedBox(width: 8),
              Text(
                "SMS Configuration",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue.shade800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            decoration: InputDecoration(
              labelText: "Contact Number",
              hintText: "Enter 10-digit number",
              prefixIcon: const Icon(Icons.phone),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            keyboardType: TextInputType.phone,
            onChanged: (value) => setState(() => smsNumber = value),
          ),
          const SizedBox(height: 12),
          TextField(
            decoration: InputDecoration(
              labelText: "Message",
              hintText: "Enter your message",
              prefixIcon: const Icon(Icons.message),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            maxLines: 3,
            onChanged: (value) => setState(() => smsMessage = value),
          ),
          if (smsInvalidMessage.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline,
                      color: Colors.red.shade700, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      smsInvalidMessage,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.red.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWhatsAppForm() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.settings, color: Colors.green.shade700, size: 20),
              const SizedBox(width: 8),
              Text(
                "WhatsApp Configuration",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.green.shade800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            decoration: InputDecoration(
              labelText: "WhatsApp Number",
              hintText: "Enter 10-digit number",
              prefixIcon: const Icon(Icons.phone),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            keyboardType: TextInputType.phone,
            onChanged: (value) => setState(() => whatsappNumber = value),
          ),
          const SizedBox(height: 12),
          TextField(
            decoration: InputDecoration(
              labelText: "Message",
              hintText: "Enter your message",
              prefixIcon: const Icon(Icons.message),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            maxLines: 3,
            onChanged: (value) => setState(() => whatsappMessage = value),
          ),
          if (whatsappInvalidMessage.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline,
                      color: Colors.red.shade700, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      whatsappInvalidMessage,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.red.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmailForm() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.settings, color: Colors.red.shade700, size: 20),
              const SizedBox(width: 8),
              Text(
                "Email Configuration",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.red.shade800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            decoration: InputDecoration(
              labelText: "Recipient Email",
              hintText: "Enter email address",
              prefixIcon: const Icon(Icons.email),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            keyboardType: TextInputType.emailAddress,
            onChanged: (value) => setState(() => emailAddress = value),
          ),
          const SizedBox(height: 12),
          TextField(
            decoration: InputDecoration(
              labelText: "Subject",
              hintText: "Enter email subject",
              prefixIcon: const Icon(Icons.subject),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            onChanged: (value) => setState(() => emailSubject = value),
          ),
          const SizedBox(height: 12),
          TextField(
            decoration: InputDecoration(
              labelText: "Content",
              hintText: "Enter email content",
              prefixIcon: const Icon(Icons.message),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            maxLines: 4,
            onChanged: (value) => setState(() => emailContent = value),
          ),
          if (emailInvalidMessage.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.shade300),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline,
                      color: Colors.red.shade700, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      emailInvalidMessage,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.red.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Message Methods",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.grey.shade50,
              Colors.white,
            ],
          ),
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                  child: Text(
                    "Choose your preferred messaging method",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                _buildMessageCard(
                  title: "SMS",
                  subtitle: "Send text messages directly",
                  icon: Icons.sms_outlined,
                  iconColor: Colors.blue,
                  isEnabled: lightSMS,
                  onToggle: (value) => setState(() => lightSMS = value),
                  onAction: _isSMSInputValid() ? SendSMS : null,
                  actionLabel: "Send SMS",
                  expandedContent: _buildSMSForm(),
                ),
                _buildMessageCard(
                  title: "Email",
                  subtitle: "Send emails to contacts",
                  icon: Icons.email_outlined,
                  iconColor: Colors.red,
                  isEnabled: lightEmail,
                  onToggle: (value) => setState(() => lightEmail = value),
                  onAction: _isEmailInputValid() ? SendEmail : null,
                  actionLabel: "Send Email",
                  expandedContent: _buildEmailForm(),
                ),
                _buildMessageCard(
                  title: "Location",
                  subtitle: "Share your current location",
                  icon: Icons.location_on_outlined,
                  iconColor: Colors.orange,
                  isEnabled: lightLocation,
                  onToggle: (value) => setState(() => lightLocation = value),
                  onAction: SendLocation,
                  actionLabel: "Get Location",
                  expandedContent: _buildLocationContent(),
                ),
                _buildMessageCard(
                  title: "WhatsApp",
                  subtitle: "Send messages via WhatsApp",
                  icon: Icons.chat_bubble_outline,
                  iconColor: Colors.green,
                  isEnabled: lightWhatsApp,
                  onToggle: (value) => setState(() => lightWhatsApp = value),
                  onAction: _isWhatsAppInputValid() ? SendWhatsApp : null,
                  actionLabel: "Send WhatsApp",
                  expandedContent: _buildWhatsAppForm(),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}