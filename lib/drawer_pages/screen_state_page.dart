import 'dart:async';

import 'package:dhm_system/controllers/AuthController.dart';
import 'package:dhm_system/database/ConfigureDB.dart';
import 'package:dhm_system/services/sms_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
  Timer? _reReminderTimer;
  bool _isProcessStarted = false;
  final AuthController _authController = Get.find<AuthController>();
  final ConfigureDBHandler _configureDBHandler = ConfigureDBHandler();

  @override
  void initState() {
    super.initState();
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

  void _stopListening() {
    _subscription?.cancel();
    _subscription = null;
    _cancelInactivityTimer();
    setState(() {
      _latestEvent = null;
    });
  }

  void _toggleProcess() {
    if (_isProcessStarted) {
      _stopListening();
      setState(() {
        _isProcessStarted = false;
      });
    } else {
      if (_authController.isLoggedIn.value) {
        _startListening();
        setState(() {
          _isProcessStarted = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Screen tracking started'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please login to start tracking'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _startInactivityTimer() async {
    _inactivityTimer?.cancel();
    _reReminderTimer?.cancel();
    
    // Get configured time interval from database
    List<Map<String, dynamic>> configurationData = await _configureDBHandler.getAllData();
    
    int timerSeconds = 10; // Default fallback
    
    if (configurationData.isNotEmpty) {
      // Find the minimum messageTime among all configured contacts
      int minHours = configurationData
          .map((contact) => int.tryParse(contact['messageTime']?.toString() ?? '1') ?? 1)
          .reduce((a, b) => a < b ? a : b);
      
      // Convert hours to seconds
      timerSeconds = minHours;
      print("Using configured time interval: $minHours hours ($timerSeconds seconds)");
    } else {
      print("No contacts configured, using default 10 seconds");
    }
    
    _inactivityTimer = Timer(Duration(seconds: timerSeconds), () {
      print("No activity for $timerSeconds seconds, sending SMS...");
      _sendSms();
      _startReReminderTimer();
    });
  }

  void _cancelInactivityTimer() {
    if (_inactivityTimer != null && _inactivityTimer!.isActive) {
      print("User active again. Timer cancelled.");
      _inactivityTimer?.cancel();
    }
    if (_reReminderTimer != null && _reReminderTimer!.isActive) {
      print("Re-reminder timer cancelled.");
      _reReminderTimer?.cancel();
    }
  }

  void _startReReminderTimer() async {
    _reReminderTimer?.cancel();
    
    // Get configured re-reminder time interval from database
    List<Map<String, dynamic>> configurationData = await _configureDBHandler.getAllData();
    
    int reReminderSeconds = 10; // Default fallback
    
    if (configurationData.isNotEmpty) {
      // Find the minimum messageRetime among all configured contacts
      int minReTime = configurationData
          .map((contact) => int.tryParse(contact['messageRetime']?.toString() ?? '1') ?? 1)
          .reduce((a, b) => a < b ? a : b);
      
      // Convert hours to seconds
      reReminderSeconds = minReTime;
      print("Using configured re-reminder interval: $minReTime hours ($reReminderSeconds seconds)");
    } else {
      print("No contacts configured, using default 10 seconds for re-reminder");
    }
    
    _reReminderTimer = Timer(Duration(seconds: reReminderSeconds), () {
      print("Re-reminder: Sending SMS after $reReminderSeconds seconds...");
      _sendSms();
      _startReReminderTimer(); // Continue the cycle
    });
  }

  void _sendSms() async {
    sendAutomaticSMS('Automatic');
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _inactivityTimer?.cancel();
    _reReminderTimer?.cancel();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Screen State"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Obx(() => Card(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    Icon(
                      _authController.isLoggedIn.value ? Icons.check_circle : Icons.cancel,
                      color: _authController.isLoggedIn.value ? Colors.green : Colors.red,
                    ),
                    SizedBox(width: 8),
                    Text(
                      _authController.isLoggedIn.value ? 'Logged in' : 'Not logged in',
                      style: TextStyle(
                        color: _authController.isLoggedIn.value ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            )),
            SizedBox(height: 16),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Icon(
                      _isProcessStarted ? Icons.track_changes : Icons.track_changes_outlined,
                      size: 48,
                      color: _isProcessStarted ? Colors.green : Colors.grey,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Screen Tracking',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    SizedBox(height: 8),
                    Text(
                      _isProcessStarted ? 'Active' : 'Inactive',
                      style: TextStyle(
                        color: _isProcessStarted ? Colors.green : Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _toggleProcess,
              icon: Icon(_isProcessStarted ? Icons.stop : Icons.play_arrow),
              label: Text(_isProcessStarted ? 'Stop Process' : 'Start Process'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _isProcessStarted ? Colors.red : Colors.green,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 16),
                textStyle: TextStyle(fontSize: 18),
              ),
            ),
            SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    Icon(Icons.info_outline),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text('Latest screen state: ${_latestEvent ?? "No events"}'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
