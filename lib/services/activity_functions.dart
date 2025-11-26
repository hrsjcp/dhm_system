

import 'package:dhm_system/database/ActivityDB.dart';
import 'package:intl/intl.dart';

void addActivityIntoDatabase(String heading, String description) async {
  final ActivityDBHandler activityDBHandler = ActivityDBHandler();
  
  await activityDBHandler.insertActivity({
    'heading': heading,
    'description': description,
    'time': DateFormat(
          'yyyy-MM-dd HH:mm a',
        ).format(DateTime.now()).toString(),
  });
  
}