import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/absen.dart';
import '../providers/absen_provider.dart';
import '../utils/theme.dart';
import 'detail_absen_page.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AbsenProvider>().loadHistory();
    });
  }

  Future<void> _delete(Absen item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Absen'),
        content: const Text('Data absensi ini akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true || item.id == null) return;
    final provider = context.read<AbsenProvider>();
    final message = await provider.deleteAbsen(item.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message ?? provider.errorMessage ?? 'Gagal menghapus data.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AbsenProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Absensi')),
      body: RefreshIndicator(
        onRefresh: provider.loadHistory,
        child: Builder(
          builder: (context) {
            if (provider.isLoading && provider.history.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (provider.history.isEmpty) {
              return ListView(
                padding: const EdgeInsets.all(24),
                children: const [
                  SizedBox(height: 120),
                  Icon(Icons.inbox_outlined, size: 56),
                  SizedBox(height: 12),
                  Center(child: Text('Belum ada riwayat absensi.')),
                ],
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: provider.history.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = provider.history[index];
                return _HistoryTile(
                  item: item,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => DetailAbsenPage(absen: item),
                      ),
                    );
                  },
                  onDelete: item.id == null ? null : () => _delete(item),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.item,
    required this.onTap,
    required this.onDelete,
  });

  final Absen item;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = DateTime.tryParse(item.attendanceDate);
    final dateText = date == null
        ? item.attendanceDate
        : DateFormat('dd MMMM yyyy', 'id_ID').format(date);
    final color = switch (item.status?.toLowerCase()) {
      'izin' => AppTheme.primary,
      'alpha' => AppTheme.danger,
      _ => AppTheme.success,
    };

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.12),
                foregroundColor: color,
                child: Icon(
                  item.isIzin ? Icons.event_busy : Icons.event_available,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dateText,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('Masuk: ${item.checkInTime ?? '-'}'),
                    Text('Pulang: ${item.checkOutTime ?? '-'}'),
                    const SizedBox(height: 6),
                    Text(
                      item.checkInAddress ??
                          item.checkInLocation ??
                          item.checkOutAddress ??
                          item.checkOutLocation ??
                          'Lokasi tidak tersedia',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Hapus absen',
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
