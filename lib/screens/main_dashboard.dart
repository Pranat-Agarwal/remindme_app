import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../theme/app_colors.dart';
import '../models/task.dart';
import 'add_modify_reminder.dart';
import 'reminder_detail_screen.dart';

class MainDashboard extends StatefulWidget {
  const MainDashboard({super.key});

  @override
  State<MainDashboard> createState() => _MainDashboardState();
}

class _MainDashboardState extends State<MainDashboard> {
  late String today;
  String selectedDay = '';
  String selectedStage = 'Starting';
  bool showCompleted = false;

  final List<String> days = const [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  final List<String> stages = const [
    'Starting',
    'Beginner',
    'Intermediate',
    'Pro',
    'Master',
  ];

  late final Box<Task> taskBox;

  @override
  void initState() {
    super.initState();
    today = _getToday();
    selectedDay = today;
    taskBox = Hive.box<Task>('tasks');

    _resetGenericTasksIfNeeded();
  }

  String _getToday() {
    const weekDays = [
      'Sunday',
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
    ];
    return weekDays[DateTime.now().weekday % 7];
  }

  bool get isLiveMode => selectedDay == today;

  // 🔁 RESET GENERIC TASKS ON NEW DAY
  void _resetGenericTasksIfNeeded() {
    final today = _getToday();

    for (final t in taskBox.values) {
      if (t.level == 'Generic' &&
          t.lastCompletedDay != null &&
          t.lastCompletedDay != today) {
        t
          ..isCompleted = false
          ..lastCompletedDay = null;
        t.save();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F4FA),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: const Text('Dashboard'),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddReminderScreen()),
          );
        },
      ),
      body: Column(
        children: [
          _daySelector(),
          _stageSelector(),
          _tabs(),
          const SizedBox(height: 8),
          Expanded(child: _taskList()),
        ],
      ),
    );
  }

  // 📋 TASK LIST
  Widget _taskList() {
    return ValueListenableBuilder(
      valueListenable: taskBox.listenable(),
      builder: (context, Box<Task> box, _) {
        final tasks = box.values.where((t) {
          final completedForDay = t.lastCompletedDay == selectedDay;
          final dayMatch = t.level == 'Generic' || t.day == selectedDay;

          final levelMatch = t.level == 'Generic' || t.level == selectedStage;

          if (!dayMatch || !levelMatch) return false;
          return showCompleted ? completedForDay : !completedForDay;
        }).toList();

        if (tasks.isEmpty) return _emptyTaskFallback();

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final task = tasks[index];
            final completedToday = task.lastCompletedDay == selectedDay;

            return _taskCard(
              title: task.title,
              time: task.time,
              status: completedToday ? 'completed' : 'pending',
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReminderDetailScreen(
                      isLiveMode: isLiveMode,
                      task: task,
                    ),
                  ),
                );

                if (result == true) {
                  setState(() {
                    showCompleted = true;
                  });
                }
              },
            );
          },
        );
      },
    );
  }

  // 📅 DAY SELECTOR
  Widget _daySelector() {
    return Container(
      height: 50,
      margin: const EdgeInsets.all(12),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: days.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final day = days[index];
          final isSelected = day == selectedDay;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedDay = day;
                showCompleted = false;
              });
              _resetGenericTasksIfNeeded();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(
                day.substring(0, 3).toUpperCase(),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : Colors.black,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // 🏋️ STAGE SELECTOR
  Widget _stageSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Stage of Exercise',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          DropdownButton<String>(
            value: selectedStage,
            underline: Container(),
            items: stages
                .map(
                  (stage) => DropdownMenuItem(
                value: stage,
                child: Text(stage),
              ),
            )
                .toList(),
            onChanged: (value) {
              setState(() => selectedStage = value!);
            },
          ),
        ],
      ),
    );
  }

  // 📑 TABS
  Widget _tabs() {
    return Row(
      children: [
        _tabButton(
          'Ongoing',
          !showCompleted,
              () => setState(() => showCompleted = false),
        ),
        _tabButton(
          'Completed',
          showCompleted,
          isLiveMode ? () => setState(() => showCompleted = true) : null,
        ),
      ],
    );
  }

  Widget _tabButton(String text, bool selected, VoidCallback? onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Opacity(
          opacity: onTap == null ? 0.4 : 1,
          child: Container(
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: selected ? AppColors.primary : Colors.transparent,
                  width: 3,
                ),
              ),
            ),
            child: Text(
              text,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: selected ? AppColors.primary : Colors.black54,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 🧾 TASK CARD
  Widget _taskCard({
    required String title,
    required String time,
    required String status,
    required VoidCallback onTap,
  }) {
    final stripeColor =
    status == 'completed' ? Colors.green : Colors.orange;

    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: ListTile(
          leading: Container(
            width: 6,
            height: 40,
            decoration: BoxDecoration(
              color: stripeColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          title: Text(title,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(time),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        ),
      ),
    );
  }

  // ⬜ EMPTY STATE
  Widget _emptyTaskFallback() {
    return Center(
      child: Text(
        'No tasks planned',
        style: TextStyle(
          color: Colors.grey.shade600,
          fontSize: 16,
        ),
      ),
    );
  }
}
