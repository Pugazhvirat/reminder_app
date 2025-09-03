import 'dart:async';
import 'dart:convert';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize notifications
  AwesomeNotifications().initialize(
    null, // default icon
    [
      NotificationChannel(
        channelKey: 'reminder_channel',
        channelName: 'Reminders',
        channelDescription: 'Daily reminder notifications',
        importance: NotificationImportance.High,
      ),
    ],
  );

  runApp(ReminderApp());
}

class ReminderApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reminder App',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: ReminderHomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// Reminder model
class ReminderItem {
  final int id;
  final String day;
  final String activity;
  final TimeOfDay time;

  ReminderItem({
    required this.id,
    required this.day,
    required this.activity,
    required this.time,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'day': day,
      'activity': activity,
      'hour': time.hour,
      'minute': time.minute,
    };
  }

  factory ReminderItem.fromMap(Map<String, dynamic> map) {
    return ReminderItem(
      id: map['id'],
      day: map['day'],
      activity: map['activity'],
      time: TimeOfDay(hour: map['hour'], minute: map['minute']),
    );
  }
}

class ReminderHomePage extends StatefulWidget {
  @override
  _ReminderHomePageState createState() => _ReminderHomePageState();
}

class _ReminderHomePageState extends State<ReminderHomePage> {
  late String selectedDay;
  TimeOfDay? selectedTime;
  String? selectedActivity;

  bool showTimePassed = false; // Flag for temporary red message

  List<ReminderItem> reminders = [];

  final List<String> days = [
    "Today", // Default "Today"
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
    "Sunday",
  ];

  final List<String> activities = [
    "Wake up",
    "Go to gym",
    "Breakfast",
    "Meetings",
    "Lunch",
    "Quick nap",
    "Go to library",
    "Dinner",
    "Go to sleep",
  ];

  Timer? timer;

  @override
  void initState() {
    super.initState();
    selectedDay = "Today";
    loadReminders();

    // Periodically rebuild to update fade colors
    timer = Timer.periodic(const Duration(seconds: 30), (_) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> pickTime() async {
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time != null) {
      setState(() {
        selectedTime = time;

        // Show red "Time Passed" message temporarily
        if (isTimePassed(selectedTime!)) {
          showTimePassed = true;
          Future.delayed(const Duration(seconds: 3), () {
            setState(() {
              showTimePassed = false;
            });
          });
        }
      });
    }
  }

  int _weekdayToInt(String day) {
    switch (day) {
      case "Today":
        return DateTime.now().weekday;
      case "Monday":
        return DateTime.monday;
      case "Tuesday":
        return DateTime.tuesday;
      case "Wednesday":
        return DateTime.wednesday;
      case "Thursday":
        return DateTime.thursday;
      case "Friday":
        return DateTime.friday;
      case "Saturday":
        return DateTime.saturday;
      case "Sunday":
        return DateTime.sunday;
      default:
        return DateTime.monday;
    }
  }

  // Save reminders to SharedPreferences
  Future<void> saveReminders() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> remindersJson = reminders
        .map((r) => jsonEncode(r.toMap()))
        .toList();
    await prefs.setStringList('reminders', remindersJson);
  }

  // Load reminders from SharedPreferences
  Future<void> loadReminders() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? remindersJson = prefs.getStringList('reminders');
    if (remindersJson != null) {
      setState(() {
        reminders = remindersJson
            .map((rJson) => ReminderItem.fromMap(jsonDecode(rJson)))
            .toList();
      });
    }
  }

  bool isTimePassed(TimeOfDay time) {
    final now = DateTime.now();
    final selected = DateTime(
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    return selected.isBefore(now);
  }

  bool hasReminderPassed(ReminderItem r) {
    final now = DateTime.now();
    int weekday = _weekdayToInt(r.day);

    if (weekday == now.weekday) {
      final reminderDate = DateTime(
        now.year,
        now.month,
        now.day,
        r.time.hour,
        r.time.minute,
      );
      return reminderDate.isBefore(now);
    }
    return false;
  }

  void scheduleReminder() async {
    if (selectedDay.isNotEmpty &&
        selectedTime != null &&
        selectedActivity != null) {
      // Prevent scheduling if time already passed
      if (isTimePassed(selectedTime!)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Selected time already passed!"),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      bool isAllowed = await AwesomeNotifications().isNotificationAllowed();
      if (!isAllowed) {
        await AwesomeNotifications().requestPermissionToSendNotifications();
      }

      int notificationId = DateTime.now().millisecondsSinceEpoch ~/ 3000;

      // Create the notification
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: notificationId,
          channelKey: 'reminder_channel',
          title: 'Reminder',
          body: selectedActivity!,
        ),
        schedule: NotificationCalendar(
          weekday: _weekdayToInt(selectedDay),
          hour: selectedTime!.hour,
          minute: selectedTime!.minute,
          second: 0,
          repeats: true,
        ),
      );

      // Add to reminders list and save
      setState(() {
        reminders.add(
          ReminderItem(
            id: notificationId,
            day: selectedDay,
            activity: selectedActivity!,
            time: selectedTime!,
          ),
        );
      });
      await saveReminders();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Reminder set for $selectedDay at ${selectedTime!.format(context)}",
          ),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select time and activity"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void deleteReminder(ReminderItem reminder) async {
    await AwesomeNotifications().cancel(reminder.id);
    setState(() {
      reminders.remove(reminder);
    });
    await saveReminders();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Reminder deleted"),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo.shade50,
      appBar: AppBar(
        title: const Text("Reminder App"),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        elevation: 4,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Day Dropdown
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: Colors.grey.shade300, blurRadius: 4),
                ],
              ),
              child: DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  labelText: "Select Day",
                ),
                value: selectedDay,
                items: days
                    .map(
                      (day) => DropdownMenuItem(value: day, child: Text(day)),
                    )
                    .toList(),
                onChanged: (value) => setState(() => selectedDay = value!),
              ),
            ),
            const SizedBox(height: 20),

            // Time Picker
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: Colors.grey.shade300, blurRadius: 4),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Select Time",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.indigo,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                        ),
                        onPressed: pickTime,
                        child: Text(
                          selectedTime != null
                              ? selectedTime!.format(context)
                              : "Choose Time",
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                  if (selectedTime != null && showTimePassed)
                    const Padding(
                      padding: EdgeInsets.only(top: 6.0, left: 4),
                      child: Text(
                        "Time Passed",
                        style: TextStyle(color: Colors.red, fontSize: 14),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Activity Dropdown
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: Colors.grey.shade300, blurRadius: 4),
                ],
              ),
              child: DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  labelText: "Select Activity",
                ),
                value: selectedActivity,
                items: activities
                    .map(
                      (activity) => DropdownMenuItem(
                        value: activity,
                        child: Text(activity),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => selectedActivity = value),
              ),
            ),
            const SizedBox(height: 30),

            // Set Reminder Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 3,
                ),
                onPressed: scheduleReminder,
                child: const Text(
                  "Set Reminder",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Display all reminders
            Expanded(
              child: reminders.isEmpty
                  ? const Center(
                      child: Text(
                        "No reminders yet",
                        style: TextStyle(fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      itemCount: reminders.length,
                      itemBuilder: (context, index) {
                        final r = reminders[index];
                        bool faded = hasReminderPassed(r);
                        return AnimatedOpacity(
                          duration: const Duration(milliseconds: 600),
                          opacity: faded ? 0.5 : 1.0,
                          child: Card(
                            color: Colors.indigo.shade100,
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            child: ListTile(
                              leading: Icon(Icons.alarm, color: Colors.indigo),
                              title: Text(
                                r.activity,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                "${r.day}, ${r.time.format(context)}",
                                style: const TextStyle(fontSize: 14),
                              ),
                              trailing: IconButton(
                                icon: Icon(Icons.delete, color: Colors.red),
                                onPressed: () => deleteReminder(r),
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
    );
  }
}
