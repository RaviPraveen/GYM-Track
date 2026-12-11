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
    required void Function() onSavedLocally,
  }) {
    final document = FirebaseFirestore.instance.collection('workouts').doc();
    final data = {
      'userId': userId,
      'exerciseName': exerciseName,
      'muscleGroup': muscleGroup,
      'sets': sets,
      'weight': weight,
      'date': Timestamp.fromDate(date),
    };
    return _saveWorkout(document, data, onSavedLocally);
  }

  Future<void> updateWorkout(
    WorkoutModel workout, {
    required void Function() onSavedLocally,
  }) {
    final document = FirebaseFirestore.instance
        .collection('workouts')
        .doc(workout.id);
    final data = {
      'exerciseName': workout.exerciseName,
      'muscleGroup': workout.muscleGroup,
      'sets': workout.sets,
      'weight': workout.weight,
      'date': Timestamp.fromDate(workout.date),
    };
    return _saveWorkout(document, data, onSavedLocally, editing: true);
  }

  Future<void> _saveWorkout(
    DocumentReference<Map<String, dynamic>> document,
    Map<String, Object> data,
    void Function() onSavedLocally, {
    bool editing = false,
  }) async {
    final localSave = document
        .snapshots(includeMetadataChanges: true)
        .where((snapshot) {
          final savedData = snapshot.data();
          return snapshot.metadata.hasPendingWrites &&
              savedData != null &&
              data.entries.every((entry) => savedData[entry.key] == entry.value);
        })
        .take(1)
        .listen((_) => onSavedLocally(), onError: (Object _) {
          // The write itself reports save errors to the form.
        });

    try {
      if (editing) {
        await document.update(data);
      } else {
        await document.set(data);
      }
    } finally {
      await localSave.cancel();
    }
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
        .snapshots(includeMetadataChanges: true)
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
                hasPendingWrites: document.metadata.hasPendingWrites,
              ),
            );
          }

          workouts.sort((first, second) => second.date.compareTo(first.date));
          return workouts;
        });
  }
}
