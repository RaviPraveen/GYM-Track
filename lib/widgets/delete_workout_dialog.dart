import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/workout_controller.dart';
import '../models/workout_model.dart';
import 'app_message.dart';

Future<void> showDeleteWorkoutDialog(
  BuildContext context,
  WorkoutModel workout,
) async {
  final controller = context.read<WorkoutController>();
  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(8),
  );

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: const Color(0xFF1C1C1C),
        insetPadding: const EdgeInsets.all(24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFF3C3C3C)),
        ),
        child: SizedBox(
          width: 342,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: Color(0xFF412727),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Image.asset(
                      'assets/images/trash.png',
                      width: 24,
                      height: 24,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Delete workout?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Are you sure you want to delete ${workout.exerciseName}? '
                  'This cannot be undone.',
                  style: const TextStyle(
                    color: Color(0xFFA5A5A5),
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 40),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(dialogContext).pop(false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 48),
                          side: const BorderSide(color: Color(0xFF3C3C3C)),
                          shape: buttonShape,
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.of(dialogContext).pop(true),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFC6413D),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 48),
                          shape: buttonShape,
                        ),
                        child: const Text('Delete'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  if (confirmed != true || !context.mounted) return;

  try {
    await controller.deleteWorkout(workout.id);
  } catch (_) {
    if (!context.mounted) return;
    showAppMessage('Could not delete the workout. Try again.', isError: true);
    return;
  }

  if (!context.mounted) return;
  showAppMessage('Workout deleted.');
}
