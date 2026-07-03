import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/router/app_router.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/profile_repository.dart';
import '../../../di.dart';
import '../../../shared/widgets/status_views.dart';
import '../cubit/profile_cubit.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileCubit(getIt<ProfileRepository>())..load(),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  Future<void> _logout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Yakin ingin keluar dari akun?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Keluar')),
        ],
      ),
    );
    if (ok != true) return;
    await getIt<AuthRepository>().logout();
    if (context.mounted) {
      Navigator.of(context)
          .pushNamedAndRemoveUntil(Routes.login, (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        automaticallyImplyLeading: false,
      ),
      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          if (state.status == ProfileStatus.loading) {
            return const LoadingView();
          }
          if (state.status == ProfileStatus.failure) {
            return ErrorView(
              message: state.error ?? 'Gagal memuat profil',
              onRetry: () => context.read<ProfileCubit>().load(),
            );
          }
          final user = state.user;
          return RefreshIndicator(
            onRefresh: () => context.read<ProfileCubit>().load(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 8),
                Center(
                  child: CircleAvatar(
                    radius: 48,
                    backgroundColor:
                        Theme.of(context).colorScheme.primaryContainer,
                    backgroundImage: (user?.profilePhoto != null &&
                            user!.profilePhoto!.startsWith('http'))
                        ? NetworkImage(user.profilePhoto!)
                        : null,
                    child: (user?.profilePhoto == null ||
                            !(user!.profilePhoto!.startsWith('http')))
                        ? const Icon(Icons.person, size: 48)
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(user?.name ?? '-',
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                Center(
                  child: Text(user?.email ?? '-',
                      style: const TextStyle(color: Colors.grey)),
                ),
                const SizedBox(height: 24),
                _MenuTile(
                  icon: Icons.edit,
                  title: 'Edit Profil',
                  onTap: () async {
                    await Navigator.of(context).pushNamed(Routes.editProfile);
                    if (context.mounted) context.read<ProfileCubit>().load();
                  },
                ),
                _MenuTile(
                  icon: Icons.history,
                  title: 'Riwayat Absensi',
                  onTap: () => Navigator.of(context).pushNamed(Routes.history),
                ),
                _MenuTile(
                  icon: Icons.school_outlined,
                  title: 'Daftar Pelatihan',
                  onTap: () =>
                      Navigator.of(context).pushNamed(Routes.trainingList),
                ),
                _MenuTile(
                  icon: Icons.people_outline,
                  title: 'Daftar Pengguna',
                  onTap: () => Navigator.of(context).pushNamed(Routes.users),
                ),
                const SizedBox(height: 12),
                _MenuTile(
                  icon: Icons.logout,
                  title: 'Keluar',
                  color: Colors.red,
                  onTap: () => _logout(context),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? color;
  const _MenuTile(
      {required this.icon,
      required this.title,
      required this.onTap,
      this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title, style: TextStyle(color: color)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
