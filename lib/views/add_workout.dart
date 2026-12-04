import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../controllers/workout_controller.dart';
import '../widgets/app_message.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/bottom_navigation.dart';

class AddWorkoutScreen extends StatefulWidget {
  const AddWorkoutScreen({super.key});

  @override
  State<AddWorkoutScreen> createState() => _AddWorkoutScreenState();
}

class _AddWorkoutScreenState extends State<AddWorkoutScreen> {
  static const _background = Color(0xFF101010);
  static const _fieldColor = Color(0xFF1C1C1C);
  static const _gold = Color(0xFFE4B84C);
  static const _muted = Color(0xFFA5A5A5);
  static const _labelStyle = TextStyle(
    color: Colors.white,
    fontWeight: FontWeight.w600,
  );

  final _formKey = GlobalKey<FormState>();
  final _exerciseController = TextEditingController();
  final _setsController = TextEditingController();
  final _weightController = TextEditingController();

  String? _muscleGroup;
  DateTime _workoutDate = DateUtils.dateOnly(DateTime.now());
  bool _saving = false;

  @override
  void dispose() {
    _exerciseController.dispose();
    _setsController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _workoutDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData(
            colorScheme: const ColorScheme.dark(
              primary: _gold,
              onPrimary: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (!mounted || pickedDate == null) return;

    setState(() => _workoutDate = pickedDate);
  }

  Future<void> _saveWorkout() async {
    if (_saving || !_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _saving = true);

    try {
      await context.read<WorkoutController>().addWorkout(
        exerciseName: _exerciseController.text.trim(),
        muscleGroup: _muscleGroup!,
        sets: int.parse(_setsController.text.trim()),
        weight: double.parse(_weightController.text.trim()),
        date: _workoutDate,
      );
    } catch (_) {
      if (!mounted) return;

      setState(() => _saving = false);
      showAppMessage('Could not save the workout. Try again.', isError: true);
      return;
    }

    if (!mounted) return;

    Navigator.of(context).pop();
    showAppMessage('Workout saved.');
  }

  InputDecoration _fieldDecoration() {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFF3C3C3C)),
    );

    return InputDecoration(
      filled: true,
      fillColor: _fieldColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      enabledBorder: border,
      border: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: _gold),
      ),
      errorStyle: const TextStyle(color: Color(0xFFFFB4AB)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      bottomNavigationBar: AppBottomNavigation(
        selectedIndex: 1,
        onTap: (index) {
          if (index == 0) {
            Navigator.of(context).pop();
            return;
          }

          showAppMessage('This tab will be connected next.');
        },
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 35, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Add workout',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Record your exercise details.',
                  style: TextStyle(color: _muted),
                ),
                const SizedBox(height: 26),
                AuthTextField(
                  label: 'Exercise name',
                  hint: 'e.g. Bench Press',
                  controller: _exerciseController,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter the exercise name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                const Text('Muscle group', style: _labelStyle),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _muscleGroup,
                  isExpanded: true,
                  dropdownColor: _fieldColor,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  iconEnabledColor: _muted,
                  decoration: _fieldDecoration(),
                  hint: const Text(
                    'Select muscle group',
                    style: TextStyle(color: _muted),
                  ),
                  items: WorkoutController.muscleGroups.map((group) {
                    return DropdownMenuItem(
                      value: group,
                      child: Text(group),
                    );
                  }).toList(),
                  onChanged: (value) {
                    _muscleGroup = value;
                  },
                  validator: (value) =>
                      value == null ? 'Select a muscle group' : null,
                ),
                const SizedBox(height: 16),
                AuthTextField(
                  label: 'Number of sets',
                  hint: 'e.g. 3',
                  controller: _setsController,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    final sets = int.tryParse(value?.trim() ?? '');
                    if (sets == null || sets < 1) {
                      return 'Enter at least one set';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                AuthTextField(
                  label: 'Weight lifted (kg)',
                  hint: 'e.g. 20',
                  controller: _weightController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (value) {
                    final weight = double.tryParse(value?.trim() ?? '');
                    if (weight == null || !weight.isFinite || weight < 0) {
                      return 'Enter a weight of 0 kg or more';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                const Text('Workout date', style: _labelStyle),
                const SizedBox(height: 8),
                InkWell(
                  onTap: _chooseDate,
                  borderRadius: BorderRadius.circular(8),
                  child: InputDecorator(
                    decoration: _fieldDecoration(),
                    child: Text(
                      DateFormat('dd MMM yyyy').format(_workoutDate),
                      style: const TextStyle(color: _muted, fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: _saving ? null : _saveWorkout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _gold,
                    foregroundColor: _background,
                    disabledBackgroundColor: _gold,
                    disabledForegroundColor: Colors.black54,
                    minimumSize: const Size(0, 52),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    _saving ? 'Saving…' : 'Save workout',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
