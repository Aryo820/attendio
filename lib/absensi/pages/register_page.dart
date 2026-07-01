import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/training.dart';
import '../providers/auth_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _batchIdController = TextEditingController();
  final _passwordController = TextEditingController();
  Batch? _selectedBatch;
  Training? _selectedTraining;
  String _gender = 'L';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().loadRegisterOptions();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _batchIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final batchId =
        _selectedBatch?.id ?? int.tryParse(_batchIdController.text.trim());
    final success = await auth.register(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      batchId: batchId!,
      trainingId: _selectedTraining!.id,
      jenisKelamin: _gender,
    );

    if (!mounted) return;
    if (success) {
      Navigator.of(context).pushNamedAndRemoveUntil('/dashboard', (_) => false);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage ?? 'Registrasi gagal.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun')),
      body: SafeArea(
        child: Consumer<AuthProvider>(
          builder: (context, auth, _) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Data Peserta',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 18),
                        CustomTextField(
                          controller: _nameController,
                          label: 'Nama',
                          prefixIcon: Icons.person_outline,
                          textInputAction: TextInputAction.next,
                          validator: _required('Nama'),
                        ),
                        const SizedBox(height: 14),
                        CustomTextField(
                          controller: _emailController,
                          label: 'Email',
                          prefixIcon: Icons.mail_outline,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: _validateEmail,
                        ),
                        const SizedBox(height: 14),
                        if (auth.batches.isEmpty)
                          CustomTextField(
                            controller: _batchIdController,
                            label: 'Batch ID',
                            prefixIcon: Icons.groups_outlined,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            validator: (value) {
                              final batchId = int.tryParse(value?.trim() ?? '');
                              if (batchId == null || batchId <= 0) {
                                return 'Batch ID wajib berupa angka.';
                              }
                              return null;
                            },
                          )
                        else
                          DropdownButtonFormField<Batch>(
                            initialValue: _selectedBatch,
                            decoration: const InputDecoration(
                              labelText: 'Batch',
                              prefixIcon: Icon(Icons.groups_outlined),
                            ),
                            items: auth.batches
                                .map(
                                  (batch) => DropdownMenuItem(
                                    value: batch,
                                    child: Text(batch.name),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) => setState(() {
                              _selectedBatch = value;
                            }),
                            validator: (value) =>
                                value == null ? 'Batch wajib dipilih.' : null,
                          ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<Training>(
                          initialValue: _selectedTraining,
                          decoration: const InputDecoration(
                            labelText: 'Training',
                            prefixIcon: Icon(Icons.school_outlined),
                          ),
                          items: auth.trainings
                              .map(
                                (training) => DropdownMenuItem(
                                  value: training,
                                  child: Text(
                                    training.title,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) => setState(() {
                            _selectedTraining = value;
                          }),
                          validator: (value) =>
                              value == null ? 'Training wajib dipilih.' : null,
                        ),
                        const SizedBox(height: 14),
                        SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(
                              value: 'L',
                              icon: Icon(Icons.male),
                              label: Text('Laki-laki'),
                            ),
                            ButtonSegment(
                              value: 'P',
                              icon: Icon(Icons.female),
                              label: Text('Perempuan'),
                            ),
                          ],
                          selected: {_gender},
                          onSelectionChanged: (values) {
                            setState(() => _gender = values.first);
                          },
                        ),
                        const SizedBox(height: 14),
                        CustomTextField(
                          controller: _passwordController,
                          label: 'Password',
                          prefixIcon: Icons.lock_outline,
                          obscureText: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Password wajib diisi.';
                            }
                            if (value.length < 6) {
                              return 'Password minimal 6 karakter.';
                            }
                            return null;
                          },
                        ),
                        if (auth.errorMessage != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            auth.errorMessage!,
                            style: TextStyle(color: theme.colorScheme.error),
                          ),
                        ],
                        const SizedBox(height: 22),
                        CustomButton(
                          label: 'Daftar',
                          icon: Icons.person_add_alt_1,
                          isLoading: auth.isLoading,
                          onPressed: _register,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  String? Function(String?) _required(String label) {
    return (value) {
      if (value == null || value.trim().isEmpty) {
        return '$label wajib diisi.';
      }
      return null;
    };
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Email wajib diisi.';
    final isValid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
    return isValid ? null : 'Format email tidak valid.';
  }
}
