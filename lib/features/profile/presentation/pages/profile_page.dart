import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:temanmu/core/bases/widgets/temanmu_button.dart';
import 'package:temanmu/core/constants/_constants.dart';
import 'package:temanmu/core/themes/_themes.dart';
import 'package:temanmu/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:temanmu/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:temanmu/features/profile/presentation/widgets/profile_background.dart';
import 'package:temanmu/features/profile/presentation/widgets/profile_caregiver_avatar.dart';
import 'package:temanmu/features/profile/presentation/widgets/profile_logout_button.dart';
import 'package:temanmu/features/profile/presentation/widgets/profile_menu_card.dart';
import 'package:temanmu/features/relationship/presentation/cubit/relationship_cubit.dart';
import 'package:temanmu/services/shared_preference_service.dart';
import 'package:temanmu/services/toast_service.dart';
import 'package:temanmu/services/router_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProfileCubit>().loadProfile();
        final roles = SharedPreferencesService.getStringList(
          PreferencesKeys.roles,
        );
        if (roles != null &&
            (roles.contains('CLIENT') || roles.contains('ROLE_CLIENT'))) {
          context.read<RelationshipCubit>().loadAcceptedRelationships();
        }
      }
    });
  }

  void _showLogoutDialog() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: BaseColors.error.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  PhosphorIcons.signOut(),
                  size: 32,
                  color: BaseColors.error.shade600,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Logout',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF101828),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Apakah Anda yakin ingin keluar?',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF6B7280),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        side: const BorderSide(
                          color: Color(0xFFD1D5DB),
                          width: 1.5,
                        ),
                      ),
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
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BaseColors.error.shade600,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Logout',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (shouldLogout == true) {
      await SharedPreferencesService.removeCreds();
      if (mounted) {
        router.go('/');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state.status == ProfileStatus.error && state.errorMessage != null) {
          ToastService.show(context, state.errorMessage!);
        }
      },
      builder: (context, state) {
        Widget content;

        if (state.status == ProfileStatus.loading && state.profile == null) {
          content = const Center(child: CircularProgressIndicator());
        } else if (state.status == ProfileStatus.error &&
            state.profile == null) {
          content = Center(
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
        } else if (state.profile == null) {
          content = const Center(child: Text('Data profil tidak tersedia'));
        } else {
          final profile = state.profile!;
          content = SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Column(
                children: [
                  // Greeting
                  Text(
                    'Hi, ${profile.name.split(' ').first}!',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF101828),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Avatar
                  ProfileAvatar(
                    imageUrl: profile.profilePicture,
                  ),
                  const SizedBox(height: 24),

                  // Content container - semi-transparent white
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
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
                        // Card 1: Informasi Profil
                        ProfileMenuCard(
                          title: 'Informasi Profil',
                          subtitle: 'Lihat dan edit informasi profil Anda',
                          onTap: () {
                            router.push('/profile/information');
                          },
                        ),
                        const SizedBox(height: 12),

                        // Card 2: Kelola Relasi
                        _buildKelolaRelasiCard(),
                        const SizedBox(height: 12),

                        // Card 3: Relasi
                        ProfileMenuCard(
                          title: 'Relasi',
                          subtitle: 'Temukan caregiver Anda',
                          onTap: () {
                            router.push('/profile/relasi');
                          },
                        ),
                        const SizedBox(height: 16),

                        // Logout button
                        ProfileLogoutButton(
                          onPressed: _showLogoutDialog,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: ProfileBackground(child: content),
        );
      },
    );
  }

  Widget _buildKelolaRelasiCard() {
    return BlocBuilder<RelationshipCubit, RelationshipState>(
      builder: (context, relationshipState) {
        final roles = SharedPreferencesService.getStringList(
          PreferencesKeys.roles,
        );
        final isClient = roles != null &&
            (roles.contains('CLIENT') || roles.contains('ROLE_CLIENT'));
        final isCaregiver = roles != null &&
            (roles.contains('CAREGIVER') || roles.contains('ROLE_CAREGIVER'));

        if (!isClient && !isCaregiver) {
          return const SizedBox.shrink();
        }

        final relationships = relationshipState.acceptedRelationships;

        return ProfileMenuCard(
          title: 'Kelola Relasi',
          subtitle: isClient
              ? 'Kelola hubungan dengan caregiver Anda'
              : 'Kelola hubungan dengan klien Anda',
          showChevron: false,
          customContent: Column(
            children: [
              // Avatar thumbnails row
              if (relationships.isNotEmpty) ...[
                SizedBox(
                  height: 56,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount:
                        relationships.length > 4 ? 4 : relationships.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final rel = relationships[index];
                      return ProfileCaregiverAvatar(
                        name: isClient
                            ? rel.caregiverName
                            : rel.clientName,
                        imageUrl: isClient
                            ? rel.caregiverProfilePicture
                            : rel.clientProfilePicture,
                        size: 50,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
              ],
              // Blue button
              SizedBox(
                width: double.infinity,
                child: TemanMuButton(
                  type: 3,
                  text: 'Buka Kelola Relasi',
                  onPressed: () {
                    router.push('/relationship');
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
