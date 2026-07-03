import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/router/app_router.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/batch_model.dart';
import '../../../data/models/training_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/master_repository.dart';
import '../../../di.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/status_views.dart';
import '../cubit/auth_cubit.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(getIt<AuthRepository>()),
      child: const _RegisterView(),
    );
  }
}

class _RegisterView extends StatefulWidget {
  const _RegisterView();

  @override
  State<_RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<_RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  String _jenisKelamin = 'L';
  int? _trainingId;
  int? _batchId;
  bool _obscure = true;

  late Future<_MasterData> _masterFuture;

  @override
  void initState() {
    super.initState();
    _masterFuture = _loadMaster();
  }

  Future<_MasterData> _loadMaster() async {
    final repo = getIt<MasterRepository>();
    final results = await Future.wait([repo.trainings(), repo.batches()]);
    return _MasterData(
      trainings: results[0] as List<TrainingModel>,
      batches: results[1] as List<BatchModel>,
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_trainingId == null || _batchId == null) {
      showSnack(context, 'Pilih pelatihan dan batch', error: true);
      return;
    }
    context.read<AuthCubit>().register(
          name: _name.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
          jenisKelamin: _jenisKelamin,
          batchId: _batchId!,
          trainingId: _trainingId!,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar')),
      body: SafeArea(
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state.status == AuthStatus.success) {
              Navigator.of(context).pushNamedAndRemoveUntil(
                  Routes.home, (route) => false);
            } else if (state.status == AuthStatus.failure) {
              showSnack(context, state.message ?? 'Registrasi gagal',
                  error: true);
            }
          },
          builder: (context, state) {
            final loading = state.status == AuthStatus.loading;
            return FutureBuilder<_MasterData>(
              future: _masterFuture,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const LoadingView();
                }
                if (snap.hasError) {
                  return ErrorView(
                    message: 'Gagal memuat data pelatihan/batch',
                    onRetry: () =>
                        setState(() => _masterFuture = _loadMaster()),
                  );
                }
                final data = snap.data!;
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppTextField(
                          controller: _name,
                          label: 'Nama Lengkap',
                          validator: (v) =>
                              Validators.required(v, field: 'Nama'),
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          controller: _email,
                          label: 'Email',
                          keyboardType: TextInputType.emailAddress,
                          validator: Validators.email,
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          controller: _password,
                          label: 'Password',
                          obscureText: _obscure,
                          validator: (v) => Validators.password(v),
                          suffixIcon: IconButton(
                            icon: Icon(_obscure
                                ? Icons.visibility_off
                                : Icons.visibility),
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text('Jenis Kelamin',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: _jenisKelamin,
                          items: const [
                            DropdownMenuItem(
                                value: 'L', child: Text('Laki-laki')),
                            DropdownMenuItem(
                                value: 'P', child: Text('Perempuan')),
                          ],
                          onChanged: (v) =>
                              setState(() => _jenisKelamin = v ?? 'L'),
                        ),
                        const SizedBox(height: 16),
                        const Text('Pelatihan',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<int>(
                          initialValue: _trainingId,
                          isExpanded: true,
                          hint: const Text('Pilih pelatihan'),
                          items: data.trainings
                              .map((t) => DropdownMenuItem(
                                    value: t.id,
                                    child: Text(t.title,
                                        overflow: TextOverflow.ellipsis),
                                  ))
                              .toList(),
                          onChanged: (v) => setState(() => _trainingId = v),
                          validator: (v) =>
                              v == null ? 'Pilih pelatihan' : null,
                        ),
                        const SizedBox(height: 16),
                        const Text('Batch',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<int>(
                          initialValue: _batchId,
                          isExpanded: true,
                          hint: const Text('Pilih batch'),
                          items: data.batches
                              .map((b) => DropdownMenuItem(
                                    value: b.id,
                                    child: Text(b.label),
                                  ))
                              .toList(),
                          onChanged: (v) => setState(() => _batchId = v),
                          validator: (v) => v == null ? 'Pilih batch' : null,
                        ),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: loading ? null : _submit,
                          child: loading
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white),
                                )
                              : const Text('Daftar'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _MasterData {
  final List<TrainingModel> trainings;
  final List<BatchModel> batches;
  _MasterData({required this.trainings, required this.batches});
}
