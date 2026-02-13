import 'dart:io';

import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/task.dart';
import '../models/inner_exercise.dart';
import '../services/notification_service.dart';
import 'update_reminder_screen.dart';

class ReminderDetailScreen extends StatefulWidget {
  final bool isLiveMode;
  final Task task;

  const ReminderDetailScreen({
    super.key,
    required this.isLiveMode,
    required this.task,
  });

  @override
  State<ReminderDetailScreen> createState() =>
      _ReminderDetailScreenState();
}

class _ReminderDetailScreenState extends State<ReminderDetailScreen> {
  late List<InnerExercise> exercises;

  @override
  void initState() {
    super.initState();
    // ✅ Load exercises from Hive task
    exercises = widget.task.exercises;
  }

  // ✅ FIXED LOGIC
  bool get allCompleted =>
      exercises.isEmpty || exercises.every((e) => e.isChecked);

  @override
  Widget build(BuildContext context) {
    final task = widget.task;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F4FA),

      // 🔝 APP BAR WITH MENU
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: const Text('Reminder Details'),
        iconTheme: const IconThemeData(
          color: Colors.white, // back arrow
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'edit') {
                _editTask();
              } else if (value == 'delete') {
                _confirmDelete();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit, size: 18),
                    SizedBox(width: 8),
                    Text('Modify'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, size: 18, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Delete'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔹 TITLE & META
            Text(
              task.title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${task.day} • ${task.time}',
              style: TextStyle(color: Colors.grey.shade700),
            ),

            const SizedBox(height: 12),

            // 🔹 TAGS (FROM HIVE)
            Wrap(
              spacing: 8,
              children: [
                _chip(task.day),
                _chip(task.level),
              ],
            ),

            const SizedBox(height: 20),

            // 🔹 IMAGES
            if (task.imagePaths.isNotEmpty) ...[
              const Text(
                'Images',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 90,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: task.imagePaths.length,
                  itemBuilder: (context, index) {
                    final path = task.imagePaths[index];
                    return GestureDetector(
                      onTap: () => _openImage(path),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          image: DecorationImage(
                            image: FileImage(File(path)),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
            ],

            // 🔹 EXERCISES
            const Text(
              'Exercises',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),

            exercises.isEmpty ? _emptyExercise() : _exerciseList(),

            const SizedBox(height: 30),

            // 🔹 MARK DONE
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed:
                widget.isLiveMode && allCompleted
                    ? _markAllDone
                    : null,
                child: const Text(
                  'MARK ALL DONE',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ✏️ MODIFY
  void _editTask() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UpdateReminderScreen(
          task: widget.task,
        ),
      ),
    );

    setState(() {}); // refresh detail UI if user comes back
  }


  // 🗑 DELETE
  void _confirmDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Reminder'),
        content: const Text(
          'This reminder will be deleted for this day only.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await widget.task.delete();
      Navigator.pop(context);
    }
  }

  // 🔔 MARK DONE (TIME-GATED)
  void _markAllDone() async {
    final now = TimeOfDay.now();

    final parts = widget.task.time.split(':');
    final taskHour = int.parse(parts[0]);
    final taskMinute =
    int.parse(parts[1].replaceAll(RegExp(r'[^0-9]'), ''));

    if (now.hour < taskHour ||
        (now.hour == taskHour && now.minute < taskMinute)) {
      return;
    }

    final today = _getToday();
    widget.task.isCompleted = true;
    widget.task.lastCompletedDay = today;
    await widget.task.save();

    NotificationService.showInstant(
      title: 'Task Completed 🎉',
      body: 'Great job! You completed this task.',
    );

    Navigator.pop(context,true);
  }

  String _getToday() {
    const days = [
      'Sunday',
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
    ];
    return days[DateTime.now().weekday % 7];
  }


  // 🖼 IMAGE PREVIEW
  void _openImage(String path) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(backgroundColor: Colors.black),
          body: Center(child: Image.file(File(path))),
        ),
      ),
    );
  }

  // 🔹 HELPERS

  Widget _chip(String text) => Chip(
    backgroundColor: AppColors.primary.withOpacity(0.1),
    label: Text(text),
  );

  Widget _exerciseList() => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      children: exercises.map((e) {
        return Row(
          children: [
            Checkbox(
              value: e.isChecked,
              onChanged: widget.isLiveMode
                  ? (val) => setState(() => e.isChecked = val!)
                  : null,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      e.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        decoration: e.isChecked
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    Text(e.reps),
                  ],
                ),
              ),
            ),
          ],
        );
      }).toList(),
    ),
  );

  Widget _emptyExercise() => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
    ),
    child: const Text(
      'No exercises added.',
      style: TextStyle(color: Colors.grey),
    ),
  );
}
