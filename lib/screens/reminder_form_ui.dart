import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/app_colors.dart';
import '../models/inner_exercise.dart';

class ReminderFormUI extends StatefulWidget {
  final String appBarTitle;
  final String buttonText;
  final VoidCallback onSave;

  final TextEditingController titleController;
  final List<InnerExercise> exercises;
  final TimeOfDay selectedTime;
  final String selectedLevel;
  final String selectedDayMode;
  final String selectedSpecificDay;
  final File? selectedImage;

  final Function(TimeOfDay) onTimeChange;
  final Function(String) onLevelChange;
  final Function(String, String) onDayChange;
  final Function(File?) onImageChange;
  final Function(InnerExercise) onAddExercise;
  final Function(InnerExercise) onDeleteExercise;

  const ReminderFormUI({
    super.key,
    required this.appBarTitle,
    required this.buttonText,
    required this.onSave,
    required this.titleController,
    required this.exercises,
    required this.selectedTime,
    required this.selectedLevel,
    required this.selectedDayMode,
    required this.selectedSpecificDay,
    required this.selectedImage,
    required this.onTimeChange,
    required this.onLevelChange,
    required this.onDayChange,
    required this.onImageChange,
    required this.onAddExercise,
    required this.onDeleteExercise,
  });

  @override
  State<ReminderFormUI> createState() => _ReminderFormUIState();
}

class _ReminderFormUIState extends State<ReminderFormUI> {
  final ImagePicker _picker = ImagePicker();

  final List<String> levels = [
    'Generic',
    'Starting',
    'Beginner',
    'Intermediate',
    'Pro',
    'Master'
  ];

  final List<String> daysOfWeek = [
    'Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'
  ];

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      widget.onImageChange(File(picked.path));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F4FA),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(widget.appBarTitle),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          _label('Title'),
          _input(widget.titleController, 'Morning Workout'),

          const SizedBox(height: 16),
          _label('Level'),
          Wrap(
            spacing: 8,
            children: levels.map((lvl) {
              final isSelected = widget.selectedLevel == lvl;
              return ChoiceChip(
                label: Text(lvl),
                selected: isSelected,
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.black),
                onSelected: (_) => widget.onLevelChange(lvl),
              );
            }).toList(),
          ),

          const SizedBox(height: 20),
          _label('Time & Day'),
          Row(children: [
            Expanded(
              child: GestureDetector(
                onTap: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: widget.selectedTime,
                  );
                  if (time != null) widget.onTimeChange(time);
                },
                child: _box(Text(widget.selectedTime.format(context))),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                onTap: () async {
                  await showModalBottomSheet(
                    context: context,
                    builder: (_) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          title: const Text('Generic (All Days)'),
                          onTap: () {
                            widget.onDayChange('Generic', 'Monday');
                            Navigator.pop(context);
                          },
                        ),
                        ...daysOfWeek.map((d) => ListTile(
                          title: Text(d),
                          onTap: () {
                            widget.onDayChange('Specific', d);
                            Navigator.pop(context);
                          },
                        ))
                      ],
                    ),
                  );
                },
                child: _box(Text(
                  widget.selectedDayMode == 'Generic'
                      ? 'Generic'
                      : widget.selectedSpecificDay,
                )),
              ),
            ),
          ]),

          const SizedBox(height: 24),
          _label('Image (Optional)'),
          if (widget.selectedImage != null)
            Container(
              height: 160,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                image: DecorationImage(
                  image: FileImage(widget.selectedImage!),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          OutlinedButton.icon(
            onPressed: _pickImage,
            icon: const Icon(Icons.image),
            label: const Text('Pick Image'),
          ),

          const SizedBox(height: 24),
          _label('Inner Exercises'),
          ...widget.exercises.map((e) => ListTile(
            title: Text(e.name),
            subtitle: Text(e.reps),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => widget.onDeleteExercise(e),
            ),
          )),
          OutlinedButton.icon(
            onPressed: () async {
              final name = TextEditingController();
              final reps = TextEditingController();
              final result = await showDialog<InnerExercise>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Add Exercise'),
                  content: Column(mainAxisSize: MainAxisSize.min, children: [
                    TextField(controller: name, decoration: const InputDecoration(labelText: 'Name')),
                    TextField(controller: reps, decoration: const InputDecoration(labelText: 'Reps')),
                  ]),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(
                        context,
                        InnerExercise(name: name.text, reps: reps.text),
                      ),
                      child: const Text('Add'),
                    ),
                  ],
                ),
              );
              if (result != null) widget.onAddExercise(result);
            },
            icon: const Icon(Icons.add),
            label: const Text('Add Exercise'),
          ),

          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: widget.onSave,
              child: Text(widget.buttonText,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16,color: Colors.white),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _label(String t) =>
      Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(t));

  Widget _input(TextEditingController c, String h) => TextField(
    controller: c,
    decoration: InputDecoration(
      hintText: h,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),
  );

  Widget _box(Widget child) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
    ),
    child: child,
  );
}
