import 'dart:async';

import 'package:dhm_system/services/sms_functions.dart';
import 'package:flutter/material.dart';
import 'package:screen_state/screen_state.dart';


class ScreenStatePage extends StatefulWidget {
  const ScreenStatePage({super.key});

  @override
  State<ScreenStatePage> createState() => _ScreenStatePageState();
}

class _ScreenStatePageState extends State<ScreenStatePage> {
  ScreenStateEvent? _latestEvent;
  final _screenStateStream = Screen();
  StreamSubscription<ScreenStateEvent>? _subscription;
  Timer? _inactivityTimer;

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  void _startListening() {
    try {
      _subscription = _screenStateStream.screenStateStream.listen((event) {
        setState(() {
          _latestEvent = event;
        });
        // print("Screen state event: $event");
        if (event == ScreenStateEvent.SCREEN_OFF) {
          print("Screen Locked");
          _startInactivityTimer();
        } else if (event == ScreenStateEvent.SCREEN_ON || event == ScreenStateEvent.SCREEN_UNLOCKED) {
          print("Screen Unlocked");
          _cancelInactivityTimer();
        }
      });
    } catch (e) {
      print("Error starting screen state listener: $e");
    }
  }

  void _startInactivityTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(Duration(seconds: 10), () {
      print("No activity for 10 seconds, sending SMS...");
      _sendSms();
    });
  }

  void _cancelInactivityTimer() {
    if (_inactivityTimer != null && _inactivityTimer!.isActive) {
      print("User active again. Timer cancelled.");
      _inactivityTimer?.cancel();
    }
  }

  void _sendSms() async {
    sendAutomaticSMS('Automatic');
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _inactivityTimer?.cancel();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Screen State"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text('Latest screen state: $_latestEvent'),
          ],
        ),
      ),
    );
  }
}
