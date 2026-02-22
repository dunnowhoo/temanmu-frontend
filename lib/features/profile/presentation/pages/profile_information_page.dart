import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:temanmu/core/bases/widgets/temanmu_button.dart';
import 'package:temanmu/core/constants/_constants.dart';
import 'package:temanmu/core/themes/_themes.dart';
import 'package:temanmu/features/profile/domain/entities/profile.dart';
import 'package:temanmu/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:temanmu/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:temanmu/features/profile/presentation/widgets/profile_background.dart';
import 'package:temanmu/features/profile/presentation/widgets/profile_form_field.dart';
import 'package:temanmu/features/profile/presentation/widgets/profile_header.dart';
import 'package:temanmu/services/shared_preference_service.dart';
import 'package:temanmu/services/toast_service.dart';

/// Profile Information page matching Figma node 2244-2353.
/// Shows profile avatar with edit button, form fields for user info,
/// and "Edit Profil" / "Simpan Perubahan" button.
class ProfileInformationPage extends StatefulWidget {
  const ProfileInformationPage({super.key});

  @override
  State<ProfileInformationPage> createState() => _ProfileInformationPageState();
}

class _ProfileInformationPageState extends State<ProfileInformationPage> {
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dateOfBirthController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProfileCubit>().loadProfile();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _dateOfBirthController.dispose();
    super.dispose();
  }

  void _initializeControllers(Profile profile) {
    _nameController.text = profile.name;
    _usernameController.text = profile.username;
    _emailController.text = profile.email;
    _phoneController.text = profile.phone ?? '';
    _dateOfBirthController.text = profile.dateOfBirth ?? '';
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (image != null) {
        context.read<ProfileCubit>().setSelectedImage(File(image.path));
      }
    } catch (e) {
      if (mounted) {
        ToastService.show(context, 'Gagal memilih gambar: ${e.toString()}');
      }
    }
  }

  Future<void> _selectDate() async {
    final state = context.read<ProfileCubit>().state;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate:
          state.profile?.dateOfBirth != null
              ? DateTime.tryParse(state.profile!.dateOfBirth!) ?? DateTime.now()
              : DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      helpText: 'Pilih Tanggal Lahir',
      cancelText: 'Batal',
      confirmText: 'Pilih',
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF51A2FF),
            onPrimary: Colors.white,
            onSurface: Colors.black,
            surface: Colors.white,
          ),
          dialogBackgroundColor: Colors.white,
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      _dateOfBirthController.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  Future<void> _saveProfile() async {
    final cubit = context.read<ProfileCubit>();
    final state = cubit.state;

    if (!state.isEditing) {
      cubit.setEditing(true);
      return;
    }

    final profileData = <String, String?>{};
    if (_nameController.text.trim().isNotEmpty &&
        _nameController.text != state.profile?.name) {
      profileData['name'] = _nameController.text.trim();
    }
    if (_usernameController.text.trim().isNotEmpty &&
        _usernameController.text != state.profile?.username) {
      profileData['username'] = _usernameController.text.trim();
    }
    if (_emailController.text.trim().isNotEmpty &&
        _emailController.text != state.profile?.email) {
      profileData['email'] = _emailController.text.trim();
    }
    if (_phoneController.text.trim().isNotEmpty &&
        _phoneController.text != state.profile?.phone) {
      profileData['phone'] = _phoneController.text.trim();
    }
    if (_dateOfBirthController.text.trim().isNotEmpty &&
        _dateOfBirthController.text != state.profile?.dateOfBirth) {
      profileData['dateOfBirth'] = _dateOfBirthController.text.trim();
    }

    String? profilePicturePath;
    if (state.selectedImage != null) {
      profilePicturePath = state.selectedImage!.path;
    }

    if (profileData.isEmpty && profilePicturePath == null) {
      cubit.setEditing(false);
      if (mounted) {
        ToastService.show(context, 'Tidak ada perubahan untuk disimpan');
      }
      return;
    }

    await cubit.updateProfile(
      name: profileData['name'],
      username: profileData['username'],
      dateOfBirth: profileData['dateOfBirth'],
      email: profileData['email'],
      phone: profileData['phone'],
      profilePicturePath: profilePicturePath,
    );

    if (profileData.containsKey('name') && state.profile != null) {
      await SharedPreferencesService.saveString(
        PreferencesKeys.displayName,
        profileData['name']!,
      );
    }

    if (!mounted) return;
    final updatedState = cubit.state;
    if (updatedState.status == ProfileStatus.success) {
      ToastService.show(context, 'Profil berhasil diperbarui');
    } else if (updatedState.status == ProfileStatus.error &&
        updatedState.errorMessage != null) {
      ToastService.show(context, updatedState.errorMessage!);
    }
  }

  void _cancelEdit() {
    final cubit = context.read<ProfileCubit>();
    final profile = cubit.state.profile;
    if (profile != null) {
      _initializeControllers(profile);
    }
    cubit.cancelEdit();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state.status == ProfileStatus.success &&
            state.profile != null &&
            _nameController.text.isEmpty) {
          _initializeControllers(state.profile!);
        }
        if (state.status == ProfileStatus.error &&
            state.errorMessage != null) {
          ToastService.show(context, state.errorMessage!);
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: ProfileBackground(
            child: SafeArea(
              child: Column(
                children: [
                  // Header
                  const ProfileHeader(title: 'Informasi Profil'),
                  // Content
                  Expanded(
                    child: _buildContent(context, state),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, ProfileState state) {
    if (state.status == ProfileStatus.loading && state.profile == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.status == ProfileStatus.error && state.profile == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              state.errorMessage ?? 'Gagal memuat profil',
              style: FontTheme.textRegular,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.read<ProfileCubit>().loadProfile(),
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }
    if (state.profile == null) {
      return const Center(child: Text('Data profil tidak tersedia'));
    }

    final profile = state.profile!;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        children: [
          // Avatar with edit button
          ProfileAvatar(
            imageUrl: profile.profilePicture,
            selectedImage: state.selectedImage,
            showEditButton: state.isEditing,
            onEditTap: _pickImage,
          ),
          const SizedBox(height: 24),

          // Form fields container
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.80),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withOpacity(0.05),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                ProfileFormField(
                  label: 'Nama',
                  controller: _nameController,
                  icon: PhosphorIcons.user(),
                  enabled: state.isEditing,
                ),
                const SizedBox(height: 16),
                ProfileFormField(
                  label: 'Username',
                  controller: _usernameController,
                  icon: PhosphorIcons.at(),
                  enabled: false,
                ),
                const SizedBox(height: 16),
                ProfileFormField(
                  label: 'Email',
                  controller: _emailController,
                  icon: PhosphorIcons.envelope(),
                  enabled: state.isEditing,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                ProfileFormField(
                  label: 'Nomor Telepon',
                  controller: _phoneController,
                  icon: PhosphorIcons.phone(),
                  enabled: state.isEditing,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                ProfileFormField(
                  label: 'Tanggal Lahir',
                  controller: _dateOfBirthController,
                  icon: PhosphorIcons.calendar(),
                  enabled: state.isEditing,
                  readOnly: true,
                  onTap: state.isEditing ? _selectDate : null,
                ),
                const SizedBox(height: 24),

                // Action buttons
                if (state.isEditing) ...[
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: state.status == ProfileStatus.saving
                              ? null
                              : _cancelEdit,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                                width: 1.5,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                'Batal',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF6B7280),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: TemanMuButton(
                          type: 3,
                          text: state.status == ProfileStatus.saving
                              ? 'Menyimpan...'
                              : 'Simpan Perubahan',
                          onPressed: state.status == ProfileStatus.saving
                              ? null
                              : _saveProfile,
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  SizedBox(
                    width: double.infinity,
                    child: TemanMuButton(
                      type: 3,
                      text: 'Edit Profil',
                      onPressed: _saveProfile,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
