import 'package:equatable/equatable.dart';

/// Model pelatihan sesuai `/api/trainings` dan `/api/trainings/{id}`.
class TrainingModel extends Equatable {
  final int id;
  final String title;
  final String? description;
  final int? participantCount;
  final String? standard;
  final String? duration;

  const TrainingModel({
    required this.id,
    required this.title,
    this.description,
    this.participantCount,
    this.standard,
    this.duration,
  });

  factory TrainingModel.fromJson(Map<String, dynamic> json) {
    return TrainingModel(
      id: (json['id'] ?? 0) as int,
      title: (json['title'] ?? '') as String,
      description: json['description'] as String?,
      participantCount: json['participant_count'] as int?,
      standard: json['standard'] as String?,
      duration: json['duration'] as String?,
    );
  }

  @override
  List<Object?> get props => [id, title];
}
