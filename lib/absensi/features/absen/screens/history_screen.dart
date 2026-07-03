import 'package:flutter/material.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/absen_model.dart';
import '../../../data/repositories/absen_repository.dart';
import '../../../di.dart';
import '../../../shared/widgets/status_views.dart';

/// Riwayat absensi + hapus data.
class HistoryScreen extends StatefulWidget {
  /// Sembunyikan AppBar bila dipakai sebagai tab.
  final bool showAppBar;
  const HistoryScreen({super.key, this.showAppBar = true});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _repo = getIt<AbsenRepository>();
  late Future<List<AbsenModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repo.history();
  }

  void _reload() => setState(() => _future = _repo.history());

  Future<void> _delete(AbsenModel item) async {
    if (item.id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Absen'),
        content: const Text('Yakin ingin menghapus data absen ini?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      final msg = await _repo.delete(item.id!);
      if (!mounted) return;
      showSnack(context, msg);
      _reload();
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = RefreshIndicator(
      onRefresh: () async => _reload(),
      child: FutureBuilder<List<AbsenModel>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }
          if (snap.hasError) {
            return ErrorView(
              message: snap.error.toString(),
              onRetry: _reload,
            );
          }
          final items = snap.data ?? [];
          if (items.isEmpty) {
            return ListView(
              children: const [
                SizedBox(height: 120),
                EmptyView(message: 'Belum ada riwayat absensi'),
              ],
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) => _HistoryTile(
              item: items[i],
              onDelete: () => _delete(items[i]),
            ),
          );
        },
      ),
    );

    if (!widget.showAppBar) return body;
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Absensi')),
      body: body,
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final AbsenModel item;
  final VoidCallback onDelete;
  const _HistoryTile({required this.item, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final date = DateFormatter.tryParse(item.attendanceDate);
    final dateLabel = date != null
        ? DateFormatter.displayDate(date)
        : (item.attendanceDate ?? '-');
    final izin = item.isIzin;

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: izin ? Colors.orange.shade100 : Colors.green.shade100,
          child: Icon(izin ? Icons.event_busy : Icons.check,
              color: izin ? Colors.orange : Colors.green),
        ),
        title: Text(dateLabel,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          izin
              ? 'Izin: ${item.alasanIzin ?? '-'}'
              : 'Masuk: ${item.checkInTime ?? '--'}  •  Keluar: ${item.checkOutTime ?? '--'}',
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
