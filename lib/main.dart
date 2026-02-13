import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:android_intent_plus/android_intent.dart';

import 'models/inner_exercise.dart';
import 'models/task.dart';
import 'services/notification_service.dart';
import 'screens/splash_screen.dart';
import 'screens/main_dashboard.dart';

Future<void> main() async {
  // 🔑 REQUIRED before async calls
  WidgetsFlutterBinding.ensureInitialized();

  // 🔐 Initialize Hive
  await Hive.initFlutter();

  // 🧩 Register Hive adapters
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(InnerExerciseAdapter());
  }

  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(TaskAdapter());
  }

  // 📦 Open boxes BEFORE UI
  await Hive.openBox<Task>('tasks');

  // ✅ APP-LEVEL STORAGE (NO MODEL NEEDED)
  await Hive.openBox('app_settings');

  // 🔔 Initialize notifications (ONCE)
  await NotificationService.init();

  // 🔐 Permissions
  await _requestNotificationPermission();
  await requestExactAlarmPermission();

  runApp(const RemindMeApp());
}

Future<void> _requestNotificationPermission() async {
  final status = await Permission.notification.status;
  if (!status.isGranted) {
    await Permission.notification.request();
  }
}

Future<void> requestExactAlarmPermission() async {
  if (!Platform.isAndroid) return;

  final settingsBox = Hive.box('app_settings');

  // 0 = not shown yet, 1 = already shown
  final int flagpermission =
  settingsBox.get('exact_alarm_flag', defaultValue: 0);

  if (flagpermission == 0) {
    final intent = AndroidIntent(
      action: 'android.settings.REQUEST_SCHEDULE_EXACT_ALARM',
    );
    await intent.launch();

    // 🚫 Never open automatically again
    await settingsBox.put('exact_alarm_flag', 1);
  }
}

class RemindMeApp extends StatelessWidget {
  const RemindMeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RemindMe',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),

      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/dashboard': (context) => const MainDashboard(),
      },
    );
  }
}
