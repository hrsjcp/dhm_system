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

  final ActivityDBHandler activityDBHandler = ActivityDBHandler();
  List<Map<String, dynamic>> activitiesData = [];

  void loadInitialData() async {
    List<Map<String, dynamic>> activityData = await activityDBHandler.getAllData();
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

  Future<void> _showClearActivityDialog() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Clear All Activities', style: TextStyle(color: Colors.red, fontSize: 18, fontWeight: FontWeight.bold),),
          content: const SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Are you sure you want to remove all the activities?'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Remove', style: TextStyle(color: Colors.red),),
              onPressed: () async {
                Navigator.of(context).pop();
                await activityDBHandler.clearAllActivityData();
                loadInitialData();
              },
            ),
            TextButton(
              child: const Text('Close'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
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
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(left: 16.0, right: 16.0),
                                child: Text(
                                  activity['time'],
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                              IconButton(onPressed: null, icon: Icon(Icons.delete, color: Colors.red,),),
                            ],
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // if(activitiesData.isNotEmpty && activitiesData != [])
                  TextButton(
                    onPressed: activitiesData.isNotEmpty ? _showClearActivityDialog : null,
                    child: Text(
                      "Clear All", style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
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
