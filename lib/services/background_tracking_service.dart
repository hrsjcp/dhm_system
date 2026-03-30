import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:screen_state/screen_state.dart';
import 'package:sms_sender/sms_sender.dart';
import 'package:geolocator/geolocator.dart';
import 'package:dhm_system/database/ConfigureDB.dart';
import 'package:dhm_system/services/location_functions.dart';
import 'package:dhm_system/services/activity_functions.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Initialize the background service
Future<void> initializeService() async {
  final service = FlutterBackgroundService();

  /// Create notification channel for Android
  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'com.hrsjp.dhm_system.foreground',
    'Screen Tracking Service',
    description: 'Tracks screen on/off/lock events in background',
    importance: Importance.max,
    showBadge: false,
  );

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Create Android Notification Channel
  if (Platform.isAndroid) {
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  await service.configure(
    androidConfiguration: AndroidConfiguration(
      // this will be executed when app is in foreground or background in isolated process
      onStart: onBackgroundServiceStart,

      // auto start service
      autoStart: false,
      isForegroundMode: true,

      notificationChannelId: 'com.hrsjp.dhm_system.foreground',
      initialNotificationTitle: 'Screen Tracking',
      initialNotificationContent: 'Tracking screen events',
      foregroundServiceNotificationId: 888,
    ),
    iosConfiguration: IosConfiguration(
      // auto start service
      autoStart: false,

      // [OPTIONAL] this will be executed when app is in foreground in isolated process
      onForeground: onBackgroundServiceStart,

      // [OPTIONAL] this will be executed when app is in background in isolates process
      onBackground: onIosBackground,
    ),
  );
}

/// iOS background handler - must return bool
@pragma('vm:entry-point')
Future<bool> onIosBackground(ServiceInstance service) async {
  print('iOS background task called');
  return true;
}

/// This is the main entry point for the background service (Android)
@pragma('vm:entry-point')
void onBackgroundServiceStart(ServiceInstance service) async {
  // Plugins must be initialized in a running isolate
  DartPluginRegistrant.ensureInitialized();

  print('Background service started');

  // Set up the service event listeners
  if (service is AndroidServiceInstance) {
    service.on('setAsForeground').listen((event) {
      service.setAsForegroundService();
    });

    service.on('setAsBackground').listen((event) {
      service.setAsBackgroundService();
    });
  }

  // Listen for stop command from main app
  service.on('stopService').listen((event) {
    print('Stop service command received');
    service.stopSelf();
  });

  // Start the screen tracking
  await _startScreenTracking(service);
}

StreamSubscription<ScreenStateEvent>? _screenSubscription;
Timer? _inactivityTimer;
Timer? _reReminderTimer;
DateTime? _screenOffTime;

Future<void> _startScreenTracking(ServiceInstance service) async {
  print('Starting screen state tracking in background');

  // Get the screen state stream
  final screenStateStream = Screen();

  _screenSubscription = screenStateStream.screenStateStream.listen((event) {
    print('Screen state event in background: $event');

    // Update notification with current state
    if (service is AndroidServiceInstance) {
      if (event == ScreenStateEvent.SCREEN_OFF) {
        service.setForegroundNotificationInfo(
          title: 'Screen Locked',
          content: 'Tracking inactive screen',
        );
      } else {
        service.setForegroundNotificationInfo(
          title: 'Screen Active',
          content: 'Tracking screen events',
        );
      }
    }

    if (event == ScreenStateEvent.SCREEN_OFF) {
      print('Screen Locked - Starting inactivity timer');
      _screenOffTime = DateTime.now();
      _startInactivityTimer(service);
      
      // Log activity
      _logActivity('Screen Off', 'Screen turned off - tracking started');
    } else if (event == ScreenStateEvent.SCREEN_ON || 
               event == ScreenStateEvent.SCREEN_UNLOCKED) {
      print('Screen Unlocked - Cancelling timers');
      _cancelTimers();
      
      // Log activity
      if (_screenOffTime != null) {
        final duration = DateTime.now().difference(_screenOffTime!);
        _logActivity('Screen On', 'Screen turned on after ${duration.inSeconds}s');
      }
    }
  });

  // Keep the service running by periodically updating
  Timer.periodic(const Duration(seconds: 5), (timer) {
    // Update notification to keep service alive
    if (service is AndroidServiceInstance) {
      service.setForegroundNotificationInfo(
        title: 'Screen Tracking Active',
        content: _screenOffTime != null 
            ? 'Screen off for ${DateTime.now().difference(_screenOffTime!).inSeconds}s'
            : 'Monitoring screen events',
      );
    }
  });
}

void _startInactivityTimer(ServiceInstance service) async {
  _cancelTimers();

  // Get configured time interval from database
  final configureDBHandler = ConfigureDBHandler();
  List<Map<String, dynamic>> configurationData = 
      await configureDBHandler.getAllData();

  int timerSeconds = 10; // Default fallback

  if (configurationData.isNotEmpty) {
    // Find the minimum messageTime among all configured contacts
    int minHours = configurationData
        .map((contact) => int.tryParse(contact['messageTime']?.toString() ?? '10') ?? 10)
        .reduce((a, b) => a < b ? a : b);
    
    timerSeconds = minHours;
    print('Using configured time interval: $minHours seconds');
  } else {
    print('No contacts configured, using default 10 seconds');
  }

  _inactivityTimer = Timer(Duration(seconds: timerSeconds), () {
    print('Inactivity timer expired - sending SMS');
    _sendSms(service, 'Screen Lock');
    _startReReminderTimer(service);
  });
}

void _startReReminderTimer(ServiceInstance service) async {
  _reReminderTimer?.cancel();

  // Get configured re-reminder time interval from database
  final configureDBHandler = ConfigureDBHandler();
  List<Map<String, dynamic>> configurationData = 
      await configureDBHandler.getAllData();

  int reReminderSeconds = 10; // Default fallback

  if (configurationData.isNotEmpty) {
    // Find the minimum messageRetime among all configured contacts
    int minReTime = configurationData
        .map((contact) => int.tryParse(contact['messageRetime']?.toString() ?? '10') ?? 10)
        .reduce((a, b) => a < b ? a : b);
    
    reReminderSeconds = minReTime;
    print('Using configured re-reminder interval: $minReTime seconds');
  } else {
    print('No contacts configured, using default 10 seconds for re-reminder');
  }

  _reReminderTimer = Timer(Duration(seconds: reReminderSeconds), () {
    print('Re-reminder timer expired - sending SMS');
    _sendSms(service, 'Re-reminder');
    _startReReminderTimer(service); // Continue the cycle
  });
}

void _cancelTimers() {
  if (_inactivityTimer != null && _inactivityTimer!.isActive) {
    print('Inactivity timer cancelled');
    _inactivityTimer?.cancel();
  }
  if (_reReminderTimer != null && _reReminderTimer!.isActive) {
    print('Re-reminder timer cancelled');
    _reReminderTimer?.cancel();
  }
}

Future<void> _sendSms(ServiceInstance service, String messageType) async {
  try {
    final configureDBHandler = ConfigureDBHandler();
    
    // Only applicable for Android (used to select SIM card if the device has dual SIM)
    List<Map<String, dynamic>> simCards = await SmsSender.getSimCards();
    
    // Check if simCards is not empty before accessing
    if (simCards.isEmpty) {
      print('No SIM cards found. Cannot send SMS.');
      _logActivity('SMS Failed', 'No SIM cards available');
      if (service is AndroidServiceInstance) {
        service.setForegroundNotificationInfo(
          title: 'SMS Failed',
          content: 'No SIM card detected',
        );
      }
      return;
    }

    List<Map<String, dynamic>> configurationData = 
        await configureDBHandler.getAllData();
    
    if (configurationData.isEmpty) {
      print('Contact details are not configured');
      _logActivity('SMS Failed', 'No contacts configured');
      if (service is AndroidServiceInstance) {
        service.setForegroundNotificationInfo(
          title: 'SMS Failed',
          content: 'No contacts configured',
        );
      }
      return;
    }

    Position position;
    try {
      position = await GetCurrentLocation();
    } catch (locError) {
      print('Error getting location: $locError');
      _logActivity('SMS Warning', 'Could not get location: $locError');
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

    int? simSlot;
    if (simCards.isNotEmpty && simCards[0].containsKey('simSlot')) {
      simSlot = simCards[0]['simSlot'];
    }

    for (var user in configurationData) {
      final recipientNumber = user['recipientNumber'] as String;
      final startIndex = recipientNumber.length > 6 ? 6 : recipientNumber.length;
      final maskedNumber = '******${recipientNumber.substring(startIndex)}';
      
      print('Sending SMS to: $maskedNumber');
      
      try {
        await SmsSender.sendSms(
          phoneNumber: recipientNumber,
          message: message,
          simSlot: simSlot ?? 0,
        );
        
        _logActivity('SMS Sent - $messageType', 
            '$messageType SMS sent to $maskedNumber');
      } catch (smsError) {
        print('Error sending SMS to $maskedNumber: $smsError');
        _logActivity('SMS Failed', 'Failed to send to $maskedNumber: $smsError');
      }
    }

    // Update notification
    if (service is AndroidServiceInstance) {
      service.setForegroundNotificationInfo(
        title: 'SMS Sent',
        content: '$messageType message sent successfully',
      );
    }
  } catch (e) {
    print('Error sending SMS: $e');
    _logActivity('SMS Failed', 'Failed to send $messageType SMS: $e');
    if (service is AndroidServiceInstance) {
      service.setForegroundNotificationInfo(
        title: 'SMS Failed',
        content: 'Error: ${e.toString()}',
      );
    }
  }
}

Future<void> _logActivity(String heading, String description) async {
  try {
    await addActivityIntoDatabase(heading, description);
    print('Activity logged: $heading - $description');
  } catch (e) {
    print('Error logging activity: $e');
  }
}

/// Start the background tracking service
Future<void> startBackgroundTracking() async {
  final service = FlutterBackgroundService();
  await service.startService();
  print('Background tracking started');
}

/// Stop the background tracking service
Future<void> stopBackgroundTracking() async {
  _screenSubscription?.cancel();
  _screenSubscription = null;
  _cancelTimers();
  
  final service = FlutterBackgroundService();
  // Send stop command to the service
  service.invoke('stopService', null);
  
  print('Background tracking stop command sent');
}

/// Check if background tracking is running
Future<bool> isBackgroundTrackingRunning() async {
  final service = FlutterBackgroundService();
  return await service.isRunning();
}