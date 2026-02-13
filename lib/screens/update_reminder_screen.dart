import 'dart:io';
import 'package:flutter/material.dart';
import '../models/task.dart';
import '../models/inner_exercise.dart';
import '../services/notification_service.dart';
import 'reminder_form_ui.dart';
import 'main_dashboard.dart';

class UpdateReminderScreen extends StatefulWidget {
  final Task task;
  const UpdateReminderScreen({super.key, required this.task});

  @override
  State<UpdateReminderScreen> createState() => _UpdateReminderScreenState();
}

class _UpdateReminderScreenState extends State<UpdateReminderScreen> {
  late TextEditingController titleController;
  late TimeOfDay selectedTime;
  late String selectedLevel;
  late String selectedSpecificDay;
  File? selectedImage;
  late List<InnerExercise> exercises;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.task.title);
    selectedLevel = widget.task.level;
    selectedSpecificDay = widget.task.day;
    exercises = List.from(widget.task.exercises);

    // ✅ KEEP ORIGINAL TIME
    selectedTime = _parseTime(widget.task.time);
  }

  @override
  Widget build(BuildContext context) {
    return ReminderFormUI(
      appBarTitle: 'Update Reminder',
      buttonText: 'UPDATE',
      titleController: titleController,
      selectedTime: selectedTime,
      selectedLevel: selectedLevel,
      selectedDayMode: 'Specific',
      selectedSpecificDay: selectedSpecificDay,
      selectedImage: selectedImage,
      exercises: exercises,
      onTimeChange: (t) => setState(() => selectedTime = t),
      onLevelChange: (l) => setState(() => selectedLevel = l),
      onDayChange: (_, d) => setState(() => selectedSpecificDay = d),
      onImageChange: (f) => setState(() => selectedImage = f),
      onAddExercise: (e) => setState(() => exercises.add(e)),
      onDeleteExercise: (e) => setState(() => exercises.remove(e)),
      onSave: _update,
    );
  }

  // 🔁 TIME PARSER
  TimeOfDay _parseTime(String time) {
    final parts = time.split(' ');
    final hm = parts[0].split(':');

    int hour = int.parse(hm[0]);
    final minute = int.parse(hm[1]);

    if (parts[1] == 'PM' && hour != 12) hour += 12;
    if (parts[1] == 'AM' && hour == 12) hour = 0;

    return TimeOfDay(hour: hour, minute: minute);
  }

  // 🔔 UPDATE + RESCHEDULE ALARM
  void _update() async {
    final now = DateTime.now();

    DateTime scheduledDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      selectedTime.hour,
      selectedTime.minute,
    );

    // 🔥 ABSOLUTELY REQUIRED
    if (scheduledDateTime.isBefore(now)) {
      scheduledDateTime = scheduledDateTime.add(const Duration(days: 1));
    }

    widget.task
      ..title = titleController.text.trim()
      ..time = selectedTime.format(context)
      ..level = selectedLevel
      ..day = selectedSpecificDay
      ..imagePaths =
      selectedImage != null ? [selectedImage!.path] : widget.task.imagePaths
      ..exercises = exercises;

    await widget.task.save();

    // 🔔 RESCHEDULE NOTIFICATION
    final notificationId =
    DateTime.now().millisecondsSinceEpoch.remainder(100000);

    await NotificationService.scheduleNotification(
      id: notificationId,
      title: widget.task.title,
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
