import 'package:flutter/material.dart';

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
