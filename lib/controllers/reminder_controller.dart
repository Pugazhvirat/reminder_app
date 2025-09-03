import 'dart:convert';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';

import '../models/reminder_item.dart';
import '../utils/shared_prefs_helper.dart';

class ReminderController {
  List<ReminderItem> reminders = [];

  // Load reminders from SharedPreferences
  Future<void> loadReminders() async {
    reminders = await SharedPrefsHelper.loadReminders();
  }

  // Save reminders to SharedPreferences
  Future<void> saveReminders() async {
    await SharedPrefsHelper.saveReminders(reminders);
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

  Future<void> scheduleReminder({
    required String day,
    required TimeOfDay time,
    required String activity,
    required BuildContext context,
  }) async {
    if (isTimePassed(time)) {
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

    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: notificationId,
        channelKey: 'reminder_channel',
        title: 'Reminder',
        body: activity,
      ),
      schedule: NotificationCalendar(
        weekday: _weekdayToInt(day),
        hour: time.hour,
        minute: time.minute,
        second: 0,
        repeats: true,
      ),
    );

    reminders.add(
      ReminderItem(
        id: notificationId,
        day: day,
        activity: activity,
        time: time,
      ),
    );
    await saveReminders();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Reminder set for $day at ${time.format(context)}"),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> deleteReminder(ReminderItem r, BuildContext context) async {
    await AwesomeNotifications().cancel(r.id);
    reminders.remove(r);
    await saveReminders();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Reminder deleted"),
        backgroundColor: Colors.red,
      ),
    );
  }
}
