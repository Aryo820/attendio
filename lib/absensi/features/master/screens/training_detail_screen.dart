import 'package:flutter/material.dart';

import '../../../data/models/training_model.dart';
import '../../../data/repositories/master_repository.dart';
import '../../../di.dart';
import '../../../shared/widgets/status_views.dart';

/// Detail pelatihan berdasarkan ID.
class TrainingDetailScreen extends StatefulWidget {
  final int id;
  const TrainingDetailScreen({super.key, required this.id});

  @override
  State<TrainingDetailScreen> createState() => _TrainingDetailScreenState();
}

class _TrainingDetailScreenState extends State<TrainingDetailScreen> {
  final _repo = getIt<MasterRepository>();
  late Future<TrainingModel> _future;

  @override
  void initState() {
    super.initState();
    _future = _repo.trainingDetail(widget.id);
  }

  void _reload() =>
      setState(() => _future = _repo.trainingDetail(widget.id));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pelatihan')),
      body: FutureBuilder<TrainingModel>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }
          if (snap.hasError) {
            return ErrorView(message: snap.error.toString(), onRetry: _reload);
          }
          final t = snap.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(t.title,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _InfoRow(label: 'ID', value: '${t.id}'),
              _InfoRow(
                  label: 'Deskripsi', value: t.description ?? 'Tidak ada'),
              _InfoRow(
                  label: 'Peserta',
                  value: t.participantCount?.toString() ?? '-'),
              _InfoRow(label: 'Standar', value: t.standard ?? '-'),
              _InfoRow(label: 'Durasi', value: t.duration ?? '-'),
            ],
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
