import 'package:flutter/material.dart';

import '../../../core/router/app_router.dart';
import '../../../data/models/training_model.dart';
import '../../../data/repositories/master_repository.dart';
import '../../../di.dart';
import '../../../shared/widgets/status_views.dart';

/// Daftar pelatihan (public).
class TrainingListScreen extends StatefulWidget {
  const TrainingListScreen({super.key});

  @override
  State<TrainingListScreen> createState() => _TrainingListScreenState();
}

class _TrainingListScreenState extends State<TrainingListScreen> {
  final _repo = getIt<MasterRepository>();
  late Future<List<TrainingModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repo.trainings();
  }

  void _reload() => setState(() => _future = _repo.trainings());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Pelatihan')),
      body: FutureBuilder<List<TrainingModel>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }
          if (snap.hasError) {
            return ErrorView(message: snap.error.toString(), onRetry: _reload);
          }
          final items = snap.data ?? [];
          if (items.isEmpty) {
            return const EmptyView(message: 'Belum ada pelatihan');
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final t = items[i];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text('${t.id}')),
                  title: Text(t.title),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context)
                      .pushNamed(Routes.trainingDetail, arguments: t.id),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
