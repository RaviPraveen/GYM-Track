import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/workout_controller.dart';
import '../widgets/bottom_navigation.dart';
import '../widgets/delete_workout_dialog.dart';
import '../widgets/workout_card.dart';
import 'add_workout.dart';
import 'bmi_calculator.dart';
import 'edit_workout.dart';
import 'progress_photos.dart';

class WorkoutHistoryScreen extends StatefulWidget {
  const WorkoutHistoryScreen({super.key});

  @override
  State<WorkoutHistoryScreen> createState() => _WorkoutHistoryScreenState();
}

class _WorkoutHistoryScreenState extends State<WorkoutHistoryScreen> {
  static const _allGroups = 'All muscle groups';
  static const _background = Color(0xFF101010);
  static const _fieldColor = Color(0xFF1C1C1C);
  static const _gold = Color(0xFFE4B84C);
  static const _muted = Color(0xFFA5A5A5);

  String _search = '';
  String _selectedGroup = _allGroups;

  void _onTabTap(int index) {
    if (index == 0) {
      Navigator.of(context).pop();
    } else if (index == 4) {
      ProgressPhotosScreen.openFromTab(context);
    } else if (index == 1 || index == 3) {
      final workouts = context.read<WorkoutController>();
      final page = index == 1
          ? const AddWorkoutScreen()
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
  }

  InputDecoration _fieldDecoration() {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFF3C3C3C)),
    );

    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: _fieldColor,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 15,
      ),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: _gold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<WorkoutController>();
    final search = _search.trim().toLowerCase();
    final visibleWorkouts = controller.workouts.where((workout) {
      final matchesSearch = workout.exerciseName.toLowerCase().contains(search);
      final matchesGroup =
          _selectedGroup == _allGroups || workout.muscleGroup == _selectedGroup;
      return matchesSearch && matchesGroup;
    }).toList();

    final count = visibleWorkouts.length;
    final recordLabel = count == 1 ? 'record' : 'records';

    return Scaffold(
      backgroundColor: _background,
      bottomNavigationBar: AppBottomNavigation(
        selectedIndex: 2,
        onTap: _onTabTap,
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 35, 24, 24),
          children: [
            const Text(
              'Workout history',
              style: TextStyle(
                color: Colors.white,
                fontSize: 27,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'View and manage your records.',
              style: TextStyle(color: _muted),
            ),
            const SizedBox(height: 26),
            TextField(
              style: const TextStyle(color: Colors.white, fontSize: 14),
              onChanged: (value) {
                setState(() => _search = value);
              },
              decoration: _fieldDecoration().copyWith(
                hintText: 'Search exercises',
                hintStyle: const TextStyle(color: _muted),
                prefixIconConstraints: const BoxConstraints(minWidth: 45),
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(left: 13, right: 11),
                  child: Image.asset(
                    'assets/images/search.png',
                    width: 21,
                    height: 21,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedGroup,
              decoration: _fieldDecoration(),
              dropdownColor: _fieldColor,
              icon: const Icon(Icons.arrow_drop_down, color: _muted),
              style: const TextStyle(color: Colors.white, fontSize: 14),
              items: [
                const DropdownMenuItem(
                  value: _allGroups,
                  child: Text(_allGroups),
                ),
                for (final group in WorkoutController.muscleGroups)
                  DropdownMenuItem(value: group, child: Text(group)),
              ],
              onChanged: (group) {
                if (group == null) return;
                setState(() => _selectedGroup = group);
              },
            ),
            const SizedBox(height: 20),
            if (controller.isLoading)
              const Center(child: CircularProgressIndicator(color: _gold))
            else if (controller.errorMessage != null)
              Text(
                controller.errorMessage!,
                style: const TextStyle(color: Color(0xFFEF8B83)),
              )
            else ...[
              Text(
                '$count workout $recordLabel',
                style: const TextStyle(color: _muted, fontSize: 13),
              ),
              const SizedBox(height: 15),
              if (visibleWorkouts.isEmpty)
                const Text(
                  'No workouts found.',
                  style: TextStyle(color: _muted),
                ),
              for (final workout in visibleWorkouts)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: WorkoutCard(
                    key: ValueKey(workout.id),
                    workout: workout,
                    onEdit: () {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ChangeNotifierProvider.value(
        value: controller,
        child: EditWorkoutScreen(workout: workout),
      ),
    ),
  );
},
                    onDelete: () => showDeleteWorkoutDialog(context, workout),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
