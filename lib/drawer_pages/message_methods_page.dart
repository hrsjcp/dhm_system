import 'package:dhm_system/services/SMSFunctions.dart';
import 'package:flutter/material.dart';

class MessageMethodPage extends StatefulWidget {
  const MessageMethodPage({super.key});

  @override
  State<MessageMethodPage> createState() => _MessageMethodPageState();
}

class _MessageMethodPageState extends State<MessageMethodPage> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Send Messages"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            OutlinedButton.icon(
              onPressed: () {
                print("Send SMS Button Pressed");
                sendSms("9978849549", "Hi, This is a test message from DHM System.");
              },
              icon: const Icon(Icons.message_outlined),
              label: const Text('Send SMS'),
            ),
          ],
        ),
      ),
    );
  }
}
