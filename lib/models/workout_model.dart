class WorkoutModel {
  const WorkoutModel({
    required this.id,
    required this.userId,
    required this.exerciseName,
    required this.muscleGroup,
    required this.sets,
    required this.weight,
    required this.date,
  });

  final String id;
  final String userId;
  final String exerciseName;
  final String muscleGroup;
  final int sets;
  final double weight;
  final DateTime date;
}
