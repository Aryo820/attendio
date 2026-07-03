import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/utils/validators.dart';
import '../../../data/repositories/profile_repository.dart';
import '../../../di.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/status_views.dart';
import '../cubit/profile_cubit.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileCubit(getIt<ProfileRepository>())..load(),
      child: const _EditProfileView(),
    );
  }
}

class _EditProfileView extends StatefulWidget {
  const _EditProfileView();

  @override
  State<_EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<_EditProfileView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  bool _prefilled = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickAndUploadPhoto() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 80,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    final ext = file.path.split('.').last.toLowerCase();
    final mime = ext == 'png' ? 'image/png' : 'image/jpeg';
    final dataUri = 'data:$mime;base64,${base64Encode(bytes)}';
    if (!mounted) return;
    final result = await context.read<ProfileCubit>().updatePhoto(dataUri);
    if (mounted) {
      showSnack(context, result.message, error: !result.success);
    }
  }

  Future<void> _saveName() async {
    if (!_formKey.currentState!.validate()) return;
    final result =
        await context.read<ProfileCubit>().updateName(_name.text.trim());
    if (!mounted) return;
    showSnack(context, result.message, error: !result.success);
    if (result.success) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profil')),
      body: BlocConsumer<ProfileCubit, ProfileState>(
        listener: (context, state) {
          if (!_prefilled && state.user != null) {
            _name.text = state.user!.name;
            _prefilled = true;
          }
        },
        builder: (context, state) {
          if (state.status == ProfileStatus.loading && state.user == null) {
            return const LoadingView();
          }
          final user = state.user;
          final photo = user?.profilePhoto;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 52,
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .primaryContainer,
                          backgroundImage:
                              (photo != null && photo.startsWith('http'))
                                  ? NetworkImage(photo)
                                  : null,
                          child: (photo == null || !photo.startsWith('http'))
                              ? const Icon(Icons.person, size: 52)
                              : null,
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: CircleAvatar(
                            radius: 18,
                            backgroundColor:
                                Theme.of(context).colorScheme.primary,
                            child: IconButton(
                              icon: const Icon(Icons.camera_alt,
                                  size: 18, color: Colors.white),
                              onPressed:
                                  state.saving ? null : _pickAndUploadPhoto,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  AppTextField(
                    controller: _name,
                    label: 'Nama',
                    validator: (v) => Validators.required(v, field: 'Nama'),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: state.saving ? null : _saveName,
                    child: state.saving
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Simpan'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
