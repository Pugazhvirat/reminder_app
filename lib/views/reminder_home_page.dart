import 'dart:async';

import 'package:flutter/material.dart';

import '../controllers/reminder_controller.dart';

class ReminderHomePage extends StatefulWidget {
  @override
  _ReminderHomePageState createState() => _ReminderHomePageState();
}

class _ReminderHomePageState extends State<ReminderHomePage> {
  final ReminderController controller = ReminderController();

  late String selectedDay;
  TimeOfDay? selectedTime;
  String? selectedActivity;
  bool showTimePassed = false;

  final List<String> days = [
    "Today",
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
    controller.loadReminders().then((_) => setState(() {}));
    timer = Timer.periodic(const Duration(seconds: 30), (_) => setState(() {}));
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
        if (controller.isTimePassed(selectedTime!)) {
          showTimePassed = true;
          Future.delayed(
            const Duration(seconds: 3),
            () => setState(() => showTimePassed = false),
          );
        }
      });
    }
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
                onPressed: () {
                  if (selectedTime != null && selectedActivity != null) {
                    controller
                        .scheduleReminder(
                          day: selectedDay,
                          time: selectedTime!,
                          activity: selectedActivity!,
                          context: context,
                        )
                        .then((_) => setState(() {}));
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Please select time and activity"),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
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
              child: controller.reminders.isEmpty
                  ? const Center(
                      child: Text(
                        "No reminders yet",
                        style: TextStyle(fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      itemCount: controller.reminders.length,
                      itemBuilder: (context, index) {
                        final r = controller.reminders[index];
                        bool faded = controller.hasReminderPassed(r);
                        return AnimatedOpacity(
                          duration: const Duration(milliseconds: 600),
                          opacity: faded ? 0.5 : 1.0,
                          child: Card(
                            color: Colors.indigo.shade300,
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
                                onPressed: () => controller
                                    .deleteReminder(r, context)
                                    .then((_) => setState(() {})),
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
