import 'package:equatable/equatable.dart';

/// Model batch sesuai `/api/batches`.
class BatchModel extends Equatable {
  final int id;
  final String batchKe;
  final String? startDate;
  final String? endDate;

  const BatchModel({
    required this.id,
    required this.batchKe,
    this.startDate,
    this.endDate,
  });

  /// Label tampilan untuk dropdown.
  String get label => 'Batch $batchKe';

  factory BatchModel.fromJson(Map<String, dynamic> json) {
    return BatchModel(
      id: (json['id'] ?? 0) as int,
      batchKe: (json['batch_ke'] ?? json['id'] ?? '').toString(),
      startDate: json['start_date'] as String?,
      endDate: json['end_date'] as String?,
    );
  }

  @override
  List<Object?> get props => [id, batchKe];
}
