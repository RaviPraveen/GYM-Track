import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/workout_model.dart';

class WorkoutService {
  Future<void> addWorkout({
    required String userId,
    required String exerciseName,
    required String muscleGroup,
    required int sets,
    required double weight,
    required DateTime date,
  }) async {
    await FirebaseFirestore.instance.collection('workouts').add({
      'userId': userId,
      'exerciseName': exerciseName,
      'muscleGroup': muscleGroup,
      'sets': sets,
      'weight': weight,
      'date': Timestamp.fromDate(date),
    });
  }

  Future<void> updateWorkout(WorkoutModel workout) {
    return FirebaseFirestore.instance
        .collection('workouts')
        .doc(workout.id)
        .update({
          'exerciseName': workout.exerciseName,
          'muscleGroup': workout.muscleGroup,
          'sets': workout.sets,
          'weight': workout.weight,
          'date': Timestamp.fromDate(workout.date),
        });
  }

  Future<void> deleteWorkout(String workoutId) {
    return FirebaseFirestore.instance
        .collection('workouts')
        .doc(workoutId)
        .delete();
  }

  Stream<List<WorkoutModel>> watchWorkouts(String userId) {
    return FirebaseFirestore.instance
        .collection('workouts')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final workouts = <WorkoutModel>[];

          for (final document in snapshot.docs) {
            final data = document.data();
            workouts.add(
              WorkoutModel(
                id: document.id,
                userId: data['userId'] as String,
                exerciseName: data['exerciseName'] as String,
                muscleGroup: data['muscleGroup'] as String,
                sets: data['sets'] as int,
                weight: (data['weight'] as num).toDouble(),
                date: (data['date'] as Timestamp).toDate(),
              ),
            );
          }

          workouts.sort((first, second) => second.date.compareTo(first.date));
          return workouts;
        });
  }
}
