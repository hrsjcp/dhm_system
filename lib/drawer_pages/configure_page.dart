import 'package:dhm_system/database/ActivityDB.dart';
import 'package:dhm_system/services/activity_functions.dart';
import 'package:flutter/material.dart';
import '../database/ConfigureDB.dart';
import 'package:dhm_system/services/CustomFlushBar.dart';

class ConfigurePage extends StatefulWidget {
  const ConfigurePage({super.key});

  @override
  State<ConfigurePage> createState() => _ConfigurePageState();
}

class _ConfigurePageState extends State<ConfigurePage> {
  final ConfigureDBHandler configureDBHandler = ConfigureDBHandler();
  final ActivityDBHandler activityDBHandler = ActivityDBHandler();

  var recipientName = "";
  var recipientNumber = "";
  var dhMessageInterval = "";
  var reReminderInterval = "";
  var isFieldEnabled = true;
  bool isExpanded = false;
  bool isRecipientNumberValid = false;
  List<Map<String, dynamic>> configurationData = [];

  void loadInitialData() async {
    List<Map<String, dynamic>> configureData =
        await configureDBHandler.getAllData();
    if (configureData.isNotEmpty || configureData != []) {
      setState(() {
        configurationData = configureData;
        if (configurationData.length >= 3) {
          isFieldEnabled = false;
        } else {
          isFieldEnabled = true;
        }
      });
    } else {
      setState(() {
        configurationData = [];
        isFieldEnabled = true;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    loadInitialData();
  }

  void saveData() async {
    if (recipientName.isNotEmpty &&
        recipientNumber.isNotEmpty &&
        dhMessageInterval.isNotEmpty &&
        reReminderInterval.isNotEmpty) {
      await configureDBHandler.insertData({
        'recipientName': recipientName,
        'recipientNumber': recipientNumber,
        'messageTime': dhMessageInterval,
        'messageRetime': reReminderInterval,
      });
      addActivityIntoDatabase("Contact Added",
          "******${recipientNumber.substring(6)} has been added as contact");
      loadInitialData();
      showCustomToast(context, 'Configuration saved successfully.');
    } else {
      showCustomToast(context, 'Please fill all fields.');
    }
  }

  void deleteContact(int id, String recipientNumber) async {
    await configureDBHandler.deleteData(id);
    addActivityIntoDatabase("Contact Removed",
        "******${recipientNumber.substring(6)} has been removed as contact");
    loadInitialData();
  }

  Future<void> _showDeleteContactDialog(int id, String recipientNumber) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
              SizedBox(width: 10),
              Text(
                'Delete Contact',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: const Text(
            'Are you sure you want to remove this contact?',
            style: TextStyle(fontSize: 16),
          ),
          actions: <Widget>[
            TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Remove',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              onPressed: () async {
                Navigator.of(context).pop();
                deleteContact(id, recipientNumber);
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
        title: const Text(
          "Configuration",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        foregroundColor: Theme.of(context).appBarTheme.foregroundColor,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Warning Banner
                if (configurationData.length >= 3)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.red.shade700),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "Maximum Contact Limit Exceeded",
                            style: TextStyle(
                              color: Colors.red.shade700,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Configured Contacts Section
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      InkWell(
                        onTap: () {
                          setState(() {
                            isExpanded = !isExpanded;
                          });
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context)
                                          .primaryColor
                                          .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      Icons.contacts,
                                      color: Theme.of(context).primaryColor,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "Configured Contacts",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "${configurationData.length} of 3 contacts",
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  isExpanded
                                      ? Icons.expand_less
                                      : Icons.expand_more,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (isExpanded)
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: const BorderRadius.only(
                              bottomLeft: Radius.circular(16),
                              bottomRight: Radius.circular(16),
                            ),
                          ),
                          child: configurationData.isEmpty
                              ? Padding(
                                  padding: const EdgeInsets.all(24.0),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.person_add_outlined,
                                        size: 48,
                                        color: Colors.grey.shade400,
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'No configured contacts',
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: configurationData.length,
                                  separatorBuilder: (context, index) =>
                                      Divider(
                                    height: 1,
                                    color: Colors.grey.shade200,
                                  ),
                                  itemBuilder: (context, index) {
                                    final item = configurationData[index];
                                    return ListTile(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                      leading: CircleAvatar(
                                        backgroundColor: Theme.of(context)
                                            .primaryColor
                                            .withValues(alpha: 0.1),
                                        child: Text(
                                          (item['recipientName'] ?? '')[0]
                                              .toUpperCase(),
                                          style: TextStyle(
                                            color: Theme.of(context)
                                                .primaryColor,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      title: Text(
                                        item['recipientName'] ?? '',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 15,
                                        ),
                                      ),
                                      subtitle: Text(
                                        item['recipientNumber'] ?? '',
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                          fontSize: 13,
                                        ),
                                      ),
                                      trailing: IconButton(
                                        onPressed: () =>
                                            _showDeleteContactDialog(
                                          item['id'],
                                          item['recipientNumber'],
                                        ),
                                        icon: Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: Colors.red.shade50,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Icon(
                                            Icons.delete_outline,
                                            color: Colors.red.shade400,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Configure Settings Section
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.settings,
                                color: Colors.blue.shade700,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 14),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Add New Contact",
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    "Configure your emergency contact",
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Recipient Name Field
                        _buildInputField(
                          label: "Recipient Name",
                          hint: "Enter contact name",
                          icon: Icons.person_outline,
                          enabled: isFieldEnabled,
                          onChanged: (value) => recipientName = value,
                          textColor: Theme.of(context).appBarTheme.foregroundColor,
                        ),
                        const SizedBox(height: 16),

                        // Recipient Number Field
                        _buildInputField(
                          label: "Recipient Number",
                          hint: "Enter 10-digit phone number",
                          icon: Icons.phone_outlined,
                          keyboardType: TextInputType.number,
                          enabled: isFieldEnabled,
                          maxLength: 10,
                          textColor: Theme.of(context).appBarTheme.foregroundColor,
                          onChanged: (value) {
                            setState(() {
                              recipientNumber = value;
                              isRecipientNumberValid = value.length == 10;
                            });
                          },
                        ),
                        const SizedBox(height: 16),

                        // DH Message Interval Field
                        _buildInputField(
                          label: "Message Interval",
                          hint: "Time in hours",
                          icon: Icons.timer_outlined,
                          keyboardType: TextInputType.number,
                          enabled: isFieldEnabled,
                          suffix: "hours",
                          textColor: Theme.of(context).appBarTheme.foregroundColor,
                          onChanged: (value) => dhMessageInterval = value,
                        ),
                        const SizedBox(height: 16),

                        // Re-Reminder Interval Field
                        _buildInputField(
                          label: "Re-Reminder Interval",
                          hint: "Time in minutes",
                          icon: Icons.notifications_outlined,
                          keyboardType: TextInputType.number,
                          enabled: isFieldEnabled,
                          suffix: "minutes",
                          textColor: Theme.of(context).appBarTheme.foregroundColor,
                          onChanged: (value) => reReminderInterval = value,
                        ),
                        const SizedBox(height: 24),

                        // Save Button
                        if (isFieldEnabled && isRecipientNumberValid)
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton.icon(
                              onPressed: saveData,
                              icon: const Icon(Icons.save_outlined, size: 22),
                              label: const Text(
                                'Save Configuration',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).primaryColor,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                elevation: 2,
                              ),
                            ),
                          ),

                        if (!isFieldEnabled)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  size: 16,
                                  color: Colors.orange.shade700,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  "Delete a contact to add a new one",
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.orange.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required String hint,
    required IconData icon,
    required bool enabled,
    Color? textColor,
    TextInputType keyboardType = TextInputType.text,
    String? suffix,
    required Function(String) onChanged,
    int? maxLength,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          enabled: enabled,
          keyboardType: keyboardType,
          onChanged: onChanged,
          maxLength: maxLength,
          style: const TextStyle(fontSize: 15),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
            prefixIcon: Icon(
              icon,
              color: enabled ? Colors.grey.shade600 : Colors.grey.shade400,
              size: 22,
            ),
            suffixText: suffix,
            suffixStyle: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 13,
            ),
            filled: true,
            fillColor: enabled ? Colors.grey.shade50 : Colors.grey.shade100,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Theme.of(context).primaryColor,
                width: 2,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            counterText: maxLength != null ? '' : null,
          ),
        ),
      ],
    );
  }
}