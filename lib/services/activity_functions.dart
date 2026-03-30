

import 'package:dhm_system/database/ActivityDB.dart';
import 'package:intl/intl.dart';

final ActivityDBHandler activityDBHandler = ActivityDBHandler();

Future<void> addActivityIntoDatabase(String heading, String description) async {
  
  await activityDBHandler.insertActivity({
    'heading': heading,
    'description': description,
    'time': DateFormat(
          'yyyy-MM-dd HH:mm a',
        ).format(DateTime.now()).toString(),
  });
  
}