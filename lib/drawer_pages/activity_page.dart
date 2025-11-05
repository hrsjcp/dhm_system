import 'package:flutter/material.dart';

class ActivityData {
  final String actityTitle;
  final String actityDetail;
  final String activityTime;

  ActivityData({
    required this.actityTitle,
    required this.actityDetail,
    required this.activityTime,
  });
}

class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key});

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {

  List<ActivityData> activities = [
    ActivityData(
      actityTitle: "Activity 1",
      actityDetail: "Details about Activity 1",
      activityTime: "2024-06-01 10:00 AM",
    ),
    ActivityData(
      actityTitle: "Activity 2",
      actityDetail: "Details about Activity 2",
      activityTime: "2024-06-01 11:00 AM",
    ),
    ActivityData(
      actityTitle: "Activity 3",
      actityDetail: "Details about Activity 3",
      activityTime: "2024-06-01 12:00 PM",
    ),
    ActivityData(
      actityTitle: "Activity 4",
      actityDetail: "Details about Activity 4",
      activityTime: "2024-06-01 01:00 PM",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Event Activities"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            // List view of activities
            Expanded(
              child: ListView.builder(
                itemCount: activities.length,
                itemBuilder: (context, index) {
                  final activity = activities[index];
                  return Card(
                    key: ValueKey(activity.actityTitle), // Add unique key
                    margin: EdgeInsets.symmetric(vertical: 5, horizontal: 15),
                    child: ListTile(
                      leading: Icon(Icons.message_outlined),
                      title: Text(activity.actityTitle),
                      subtitle: Text(activity.actityDetail),
                      trailing: Text(
                        activity.activityTime,
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    "Total Activities: ${activities.length}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
