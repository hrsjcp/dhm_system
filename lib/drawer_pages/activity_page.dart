import 'package:dhm_system/database/ActivityDB.dart';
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

  final activityDBHandler = ActivityDBHandler();
  List<Map<String, dynamic>> activitiesData = [];

  void loadInitialData() async {
    List<Map<String, dynamic>> activityData = await activityDBHandler.getAllData();
    print(activityData);
    if (activityData.isNotEmpty || activityData != []) {
      setState(() {
        activitiesData = activityData;
      });
    } else {
      setState(() {
        activitiesData = [];
      });
    }
  }

  @override
  void initState() {
    super.initState();
    loadInitialData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Event Activities"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            if (activitiesData.isEmpty || activitiesData == [])
              Card(
                margin: EdgeInsets.symmetric(vertical: 5, horizontal: 15),
                child: ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text("No activities available"),
                ),
              ),
            // List view of activities
            if (activitiesData.isNotEmpty && activitiesData != [])
              Expanded(
                child: ListView.builder(
                  itemCount: activitiesData.length,
                  itemBuilder: (context, index) {
                    final activity = activitiesData[index];
                    return Card(
                      margin: EdgeInsets.symmetric(vertical: 5, horizontal: 15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ListTile(
                            title: Text(
                              activity['heading'],
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Text(activity['description']),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 16.0, bottom: 8.0),
                            child: Text(
                              activity['time'],
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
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
                    "Total Activities: ${activitiesData.length}",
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
