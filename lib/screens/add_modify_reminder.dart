import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/task.dart';
import '../models/inner_exercise.dart';
import '../services/notification_service.dart';
import 'reminder_form_ui.dart';
import 'main_dashboard.dart';

class AddReminderScreen extends StatefulWidget {
  const AddReminderScreen({super.key});

  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  final titleController = TextEditingController();

  TimeOfDay selectedTime = TimeOfDay.now();
  String selectedLevel = 'Generic';

  String selectedDayMode = 'Generic';
  String selectedSpecificDay = 'Monday';

  File? selectedImage;
  final List<InnerExercise> exercises = [];

  @override
  Widget build(BuildContext context) {
    return ReminderFormUI(
      appBarTitle: 'Add Reminder',
      buttonText: 'ADD',
      titleController: titleController,
      selectedTime: selectedTime,
      selectedLevel: selectedLevel,
      selectedDayMode: selectedDayMode,
      selectedSpecificDay: selectedSpecificDay,
      selectedImage: selectedImage,
      exercises: exercises,
      onTimeChange: (t) => setState(() => selectedTime = t),
      onLevelChange: (l) => setState(() => selectedLevel = l),
      onDayChange: (mode, day) => setState(() {
        selectedDayMode = mode;
        selectedSpecificDay = day;
      }),
      onImageChange: (f) => setState(() => selectedImage = f),
      onAddExercise: (e) => setState(() => exercises.add(e)),
      onDeleteExercise: (e) => setState(() => exercises.remove(e)),
      onSave: _save,
    );
  }

  void _save() async {
    if (titleController.text.trim().isEmpty) return;

    final box = Hive.box<Task>('tasks');
    final now = DateTime.now();

    // 🕒 CREATE FUTURE DATE TIME (CRITICAL)
    DateTime scheduledDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      selectedTime.hour,
      selectedTime.minute,
    );

    // 🔥 IF TIME PASSED → SCHEDULE NEXT DAY
    if (scheduledDateTime.isBefore(now)) {
      scheduledDateTime = scheduledDateTime.add(const Duration(days: 1));
    }

    // 💾 SAVE TASK
    final task = Task(
      title: titleController.text.trim(),
      time: selectedTime.format(context),
      day: selectedDayMode == 'Generic' ? 'ALL' : selectedSpecificDay,
      level: selectedLevel,
      imagePaths: selectedImage != null ? [selectedImage!.path] : [],
      exercises: exercises,
      isCompleted: false,
    );

    await box.add(task);

    // 🔔 SCHEDULE NOTIFICATION (THIS WAS MISSING)
    final notificationId =
    DateTime.now().millisecondsSinceEpoch.remainder(100000);

    await NotificationService.scheduleNotification(
      id: notificationId,
      title: task.title,
      body: 'It’s time for your reminder',
      scheduledTime: scheduledDateTime,
    );

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MainDashboard()),
          (_) => false,
    );
  }
}
