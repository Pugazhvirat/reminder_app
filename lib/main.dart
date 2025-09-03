import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';

import 'views/reminder_home_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  AwesomeNotifications().initialize(null, [
    NotificationChannel(
      channelKey: 'reminder_channel',
      channelName: 'Reminders',
      channelDescription: 'Daily reminder notifications',
      importance: NotificationImportance.High,
    ),
  ]);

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
