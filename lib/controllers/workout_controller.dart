import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/workout_model.dart';
import '../services/workout_service.dart';

class WorkoutController extends ChangeNotifier {
  static const muscleGroups = ['Chest', 'Back', 'Legs', 'Shoulders', 'Arms'];
  static const _recentWorkoutLimit = 2;

  WorkoutController({required this.userId}) {
    _subscription = _service
        .watchWorkouts(userId)
        .listen(_updateWorkouts, onError: _handleError);
  }

  final String userId;
  final _service = WorkoutService();
  late final StreamSubscription<List<WorkoutModel>> _subscription;

  List<WorkoutModel> _workouts = const [];
  bool _isLoading = true;
  String? _errorMessage;

  List<WorkoutModel> get workouts => _workouts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get totalWorkouts => _workouts.length;
  List<WorkoutModel> get recentWorkouts =>
      _workouts.take(_recentWorkoutLimit).toList();

  Future<void> addWorkout({
    required String exerciseName,
    required String muscleGroup,
    required int sets,
    required double weight,
    required DateTime date,
    required VoidCallback onSavedLocally,
  }) {
    return _service.addWorkout(
      userId: userId,
      exerciseName: exerciseName.trim(),
      muscleGroup: muscleGroup,
      sets: sets,
      weight: weight,
      date: date,
      onSavedLocally: onSavedLocally,
    );
  }

  Future<void> updateWorkout({
    required String workoutId,
    required String exerciseName,
    required String muscleGroup,
    required int sets,
    required double weight,
    required DateTime date,
    required VoidCallback onSavedLocally,
  }) {
    return _service.updateWorkout(
      WorkoutModel(
        id: workoutId,
        userId: userId,
        exerciseName: exerciseName.trim(),
        muscleGroup: muscleGroup,
        sets: sets,
        weight: weight,
        date: date,
      ),
      onSavedLocally: onSavedLocally,
    );
  }

  Future<void> deleteWorkout(String workoutId) {
    return _service.deleteWorkout(workoutId);
  }

  int get totalSets {
    int total = 0;
    for (final workout in _workouts) {
      total += workout.sets;
    }
    return total;
  }

  double get totalWeight {
    double total = 0;
    for (final workout in _workouts) {
      total += workout.weight;
    }
    return total;
  }

  int get todayWorkoutCount {
    final today = DateTime.now();
    int count = 0;
    for (final workout in _workouts) {
      final date = workout.date.toLocal();
      if (date.year == today.year &&
          date.month == today.month &&
          date.day == today.day) {
        count++;
      }
    }
    return count;
  }

  void _updateWorkouts(List<WorkoutModel> workouts) {
    _workouts = List.unmodifiable(workouts);
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

  void _handleError(Object error) {
    _isLoading = false;
    _errorMessage = 'Could not load workouts.';
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
