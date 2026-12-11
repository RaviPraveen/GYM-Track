import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../controllers/workout_controller.dart';
import '../models/workout_model.dart';
import '../widgets/app_message.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/bottom_navigation.dart';
import 'bmi_calculator.dart';
import 'progress_photos.dart';
import 'workout_history.dart';

class AddWorkoutScreen extends StatelessWidget {
  const AddWorkoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const WorkoutFormScreen();
  }
}

class WorkoutFormScreen extends StatefulWidget {
  const WorkoutFormScreen({super.key, this.workout});

  final WorkoutModel? workout;

  @override
  State<WorkoutFormScreen> createState() => _WorkoutFormScreenState();
}

class _WorkoutFormScreenState extends State<WorkoutFormScreen> {
  static const _background = Color(0xFF101010);
  static const _gold = Color(0xFFE4B84C);
  static const _muted = Color(0xFFA5A5A5);
  static const _labelStyle = TextStyle(
    color: Colors.white,
    fontWeight: FontWeight.w600,
  );
  static const _fieldColor = Color(0xFF1C1C1C);

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _exerciseController;
  late final TextEditingController _setsController;
  late final TextEditingController _weightController;
  late DateTime _workoutDate;
  String? _muscleGroup;
  bool _saving = false;

  @override
  void initState() {
    super.initState();

    final workout = widget.workout;
    final weight = workout?.weight.toString() ?? '';

    _exerciseController = TextEditingController(text: workout?.exerciseName);
    _setsController = TextEditingController(text: workout?.sets.toString());
    _weightController = TextEditingController(
      text: weight.endsWith('.0')
          ? weight.substring(0, weight.length - 2)
          : weight,
    );
    _muscleGroup = workout?.muscleGroup;
    _workoutDate = workout?.date.toLocal() ?? DateUtils.dateOnly(DateTime.now());
  }

  @override
  void dispose() {
    _exerciseController.dispose();
    _setsController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _closeForm() {
    Navigator.of(context).pop();
  }

  Future<void> _chooseDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _workoutDate,
      firstDate: DateTime(1900),
      lastDate: _workoutDate.isAfter(today) ? _workoutDate : today,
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

    final controller = context.read<WorkoutController>();
    final original = widget.workout;
    final exerciseName = _exerciseController.text.trim();
    final sets = int.parse(_setsController.text.trim());
    final weight = double.parse(_weightController.text.trim());

    FocusScope.of(context).unfocus();
    setState(() => _saving = true);

    var closedAfterLocalSave = false;

    void onSavedLocally() {
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      closedAfterLocalSave = true;
      _closeForm();
      showAppMessage('Workout saved on this device.');
    }

    try {
      if (original == null) {
        await controller.addWorkout(
          exerciseName: exerciseName,
          muscleGroup: _muscleGroup!,
          sets: sets,
          weight: weight,
          date: _workoutDate,
          onSavedLocally: onSavedLocally,
        );
      } else {
        await controller.updateWorkout(
          workoutId: original.id,
          exerciseName: exerciseName,
          muscleGroup: _muscleGroup!,
          sets: sets,
          weight: weight,
          date: _workoutDate,
          onSavedLocally: onSavedLocally,
        );
      }
    } catch (_) {
      if (closedAfterLocalSave) {
        showAppMessage('Could not sync the workout.', isError: true);
        return;
      }
      if (!mounted) return;
      setState(() => _saving = false);
      showAppMessage('Could not save the workout. Try again.', isError: true);
      return;
    }

    if (!mounted || closedAfterLocalSave) return;
    _closeForm();
    showAppMessage(original == null ? 'Workout saved.' : 'Workout updated.');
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
    final editing = widget.workout != null;
    final buttonText = editing ? 'Update workout' : 'Save workout';

    return Scaffold(
      backgroundColor: _background,
      bottomNavigationBar: editing
          ? null
          : AppBottomNavigation(
              selectedIndex: 1,
              onTap: (index) {
                if (_saving) return;
                if (index == 0) {
                  _closeForm();
                } else if (index == 4) {
                  ProgressPhotosScreen.openFromTab(context);
                } else if (index == 2 || index == 3) {
                  final workouts = context.read<WorkoutController>();
                  final page = index == 2
                      ? const WorkoutHistoryScreen()
                      : const BmiCalculatorScreen();

                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) => ChangeNotifierProvider.value(
                        value: workouts,
                        child: page,
                      ),
                    ),
                  );
                }
              },
            ),
      body: SafeArea(
        bottom: editing,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 35, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    if (editing) ...[
                      IconButton(
                        onPressed: _saving ? null : _closeForm,
                        tooltip: 'Back',
                        padding: EdgeInsets.zero,
                        alignment: Alignment.centerLeft,
                        constraints: const BoxConstraints.tightFor(
                          width: 38,
                          height: 38,
                        ),
                        icon: Image.asset(
                          'assets/images/arrow.png',
                          width: 20,
                          height: 20,
                        ),
                      ),
                    ],
                    Text(
                      editing ? 'Edit workout' : 'Add workout',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  editing
                      ? 'Update your exercise details.'
                      : 'Record your exercise details.',
                  style: const TextStyle(color: _muted),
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
                  items: [
                    for (final group in WorkoutController.muscleGroups)
                      DropdownMenuItem(value: group, child: Text(group)),
                  ],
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
                    minimumSize: const Size(0, 52),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    _saving ? 'Saving…' : buttonText,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (editing) ...[
                  const SizedBox(height: 14),
                  OutlinedButton(
                    onPressed: _saving ? null : _closeForm,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 52),
                      side: const BorderSide(color: Color(0xFF3C3C3C)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
