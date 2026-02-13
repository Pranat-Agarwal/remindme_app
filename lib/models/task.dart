import 'package:hive/hive.dart';
import 'inner_exercise.dart';

part 'task.g.dart';

@HiveType(typeId: 0)
class Task extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  String time;

  @HiveField(2)
  String day;

  @HiveField(3)
  bool isCompleted;

  @HiveField(4)
  List<String> imagePaths;

  @HiveField(5)
  List<InnerExercise> exercises;

  @HiveField(6)
  String level;

  @HiveField(7)
  String? lastCompletedDay;


  Task({
    required this.title,
    required this.time,
    required this.day,
    this.isCompleted = false,        // ✅ default false
    this.lastCompletedDay,           // ✅ optional
    this.imagePaths = const [],
    this.exercises = const [],
    this.level = 'Generic',
  });
}
