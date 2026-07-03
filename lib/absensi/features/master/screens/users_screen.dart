import 'package:flutter/material.dart';

import '../../../data/models/user_model.dart';
import '../../../data/repositories/master_repository.dart';
import '../../../di.dart';
import '../../../shared/widgets/status_views.dart';

/// Daftar seluruh pengguna.
class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final _repo = getIt<MasterRepository>();
  late Future<List<UserModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repo.users();
  }

  void _reload() => setState(() => _future = _repo.users());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Pengguna')),
      body: FutureBuilder<List<UserModel>>(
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
            return const EmptyView(message: 'Belum ada pengguna');
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final u = items[i];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(u.name.isNotEmpty
                        ? u.name[0].toUpperCase()
                        : '?'),
                  ),
                  title: Text(u.name),
                  subtitle: Text(u.email),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
