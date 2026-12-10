import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../controllers/workout_controller.dart';

import '../widgets/bottom_navigation.dart';
import '../widgets/delete_workout_dialog.dart';
import '../widgets/summary_card.dart';
import '../widgets/workout_card.dart';
import 'add_workout.dart';
import 'bmi_calculator.dart';
import 'edit_workout.dart';
import 'progress_photos.dart';
import 'workout_history.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openWorkoutPage(BuildContext context, Widget page) {
    final workouts = context.read<WorkoutController>();

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChangeNotifierProvider.value(
          value: workouts,
          child: page,
        ),
      ),
    );
  }



  @override
  Widget build(BuildContext context) {
    final workouts = context.watch<WorkoutController>();
    final waitingForData = workouts.isLoading || workouts.errorMessage != null;
    final totalWeight = NumberFormat('0.##').format(workouts.totalWeight);

    return Scaffold(
      backgroundColor: const Color(0xFF101010),
      bottomNavigationBar: AppBottomNavigation(
        selectedIndex: 0,
        onTap: (index) {
          if (index == 1) {
            _openWorkoutPage(context, const AddWorkoutScreen());
          } else if (index == 2) {
            _openWorkoutPage(context, const WorkoutHistoryScreen());
          } else if (index == 3) {
            _openWorkoutPage(context, const BmiCalculatorScreen());
          } else if (index == 4) {
            _openWorkoutPage(context, const ProgressPhotosScreen());
          }
        },
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 38, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'GymTrack',
                style: TextStyle(
                  color: Color(0xFFF5F5F5),
                  fontSize: 27,
                  height: 32 / 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'Good to see you!',
                style: TextStyle(
                  color: Color(0xFFA5A5A5),
                  fontSize: 14,
                  height: 16 / 14,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SummaryCard(
                      title: 'Total workouts',
                      value: waitingForData
                          ? '—'
                          : workouts.totalWorkouts.toString(),
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: SummaryCard(
                      title: 'Total weight',
                      value: waitingForData ? '—' : '$totalWeight kg',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),
              ElevatedButton(
                onPressed: () =>
                    _openWorkoutPage(context, const AddWorkoutScreen()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE4B84C),
                  foregroundColor: const Color(0xFF101010),
                  minimumSize: const Size(0, 52),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Add workout',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 34),
              const Text(
                'Recent workouts',
                style: TextStyle(
                  color: Color(0xFFF5F5F5),
                  fontSize: 20,
                  height: 23 / 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              if (workouts.isLoading)
                const SizedBox(
                  height: 94,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFFE4B84C),
                    ),
                  ),
                )
              else if (workouts.errorMessage != null)
                Text(
                  workouts.errorMessage!,
                  style: const TextStyle(color: Color(0xFFEF8B83)),
                )
              else if (workouts.recentWorkouts.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    'No workouts yet.',
                    style: TextStyle(color: Color(0xFFA5A5A5)),
                  ),
                )
              else
                for (final workout in workouts.recentWorkouts)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 13),
                    child: WorkoutCard(
                      key: ValueKey(workout.id),
                      workout: workout,
                      onEdit: () => _openWorkoutPage(
                        context,
                        EditWorkoutScreen(workout: workout),
                      ),
                      onDelete: () => showDeleteWorkoutDialog(context, workout),
                    ),
                  ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () =>
                      _openWorkoutPage(context, const WorkoutHistoryScreen()),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFE4B84C),
                    padding: EdgeInsets.zero,
                  ),
                  child: const Text(
                    'View workout history',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
