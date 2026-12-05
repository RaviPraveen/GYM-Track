import 'package:flutter/material.dart';

import '../models/workout_model.dart';
import 'add_workout.dart';

class EditWorkoutScreen extends StatelessWidget {
  const EditWorkoutScreen({super.key, required this.workout});

  final WorkoutModel workout;

  @override
  Widget build(BuildContext context) {
    return WorkoutFormScreen(workout: workout);
  }
}
