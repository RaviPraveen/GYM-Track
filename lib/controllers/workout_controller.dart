import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/workout_model.dart';
import '../services/workout_service.dart';

class WorkoutController extends ChangeNotifier {
  static const _recentWorkoutLimit = 2;

  WorkoutController({required String userId}) {
    _subscription = WorkoutService()
        .watchWorkouts(userId)
        .listen(_updateWorkouts, onError: _handleError);
  }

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

  int get totalSets {
    int total = 0;
    for (final workout in _workouts) {
      total += workout.sets;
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
