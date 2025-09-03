import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/reminder_item.dart';

class SharedPrefsHelper {
  static const String _key = 'reminders';

  static Future<void> saveReminders(List<ReminderItem> reminders) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> remindersJson = reminders
        .map((r) => jsonEncode(r.toMap()))
        .toList();
    await prefs.setStringList(_key, remindersJson);
  }

  static Future<List<ReminderItem>> loadReminders() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? remindersJson = prefs.getStringList(_key);
    if (remindersJson != null) {
      return remindersJson
          .map((rJson) => ReminderItem.fromMap(jsonDecode(rJson)))
          .toList();
    }
    return [];
  }
}
