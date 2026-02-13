import 'package:hive/hive.dart';

part 'inner_exercise.g.dart';

@HiveType(typeId: 1) // ⚠️ must be UNIQUE
class InnerExercise {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final String reps;

  @HiveField(2)
  bool isChecked;

  InnerExercise({
    required this.name,
    required this.reps,
    this.isChecked = false,
  });
}
