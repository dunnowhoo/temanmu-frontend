import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:temanmu/core/constants/_constants.dart';
import 'package:temanmu/core/themes/_themes.dart';
import 'package:temanmu/features/profile/presentation/widgets/profile_background.dart';
import 'package:temanmu/features/profile/presentation/widgets/profile_caregiver_avatar.dart';
import 'package:temanmu/features/profile/presentation/widgets/profile_header.dart';
import 'package:temanmu/features/relationship/presentation/cubit/relationship_cubit.dart';
import 'package:temanmu/features/relationship/domain/entities/relationship.dart'
    as relationship_entity;
import 'package:temanmu/services/shared_preference_service.dart';

/// Profile Relasi page matching Figma node 2244-2610.
/// Shows horizontal avatar row, search bar, and relationship cards.
class ProfileRelasiPage extends StatefulWidget {
  const ProfileRelasiPage({super.key});

  @override
  State<ProfileRelasiPage> createState() => _ProfileRelasiPageState();
}

class _ProfileRelasiPageState extends State<ProfileRelasiPage> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<RelationshipCubit>().loadAcceptedRelationships();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RelationshipCubit, RelationshipState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: ProfileBackground(
            child: SafeArea(
              child: Column(
                children: [
                  const ProfileHeader(title: 'Relasi'),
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

  Widget _buildContent(BuildContext context, RelationshipState state) {
    if (state.status == RelationshipCubitStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.status == RelationshipCubitStatus.error) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              state.errorMessage ?? 'Gagal memuat relasi',
              style: FontTheme.textRegular,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () =>
                  context.read<RelationshipCubit>().loadAcceptedRelationships(),
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }

    final roles = SharedPreferencesService.getStringList(PreferencesKeys.roles);
    final isClient = roles != null &&
        (roles.contains('CLIENT') || roles.contains('ROLE_CLIENT'));

    final relationships = state.acceptedRelationships;

    // Filter by search query
    final filtered = _searchQuery.isEmpty
        ? relationships
        : relationships.where((rel) {
            final name =
                isClient ? (rel.caregiverName ?? '') : (rel.clientName ?? '');
            return name.toLowerCase().contains(_searchQuery.toLowerCase());
          }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Horizontal avatar row
          if (relationships.isNotEmpty) ...[
            SizedBox(
              height: 90,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: relationships.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final rel = relationships[index];
                  final name = isClient
                      ? rel.caregiverName
                      : rel.clientName;
                  final imageUrl = isClient
                      ? rel.caregiverProfilePicture
                      : rel.clientProfilePicture;
                  return ProfileCaregiverAvatar(
                    name: name,
                    imageUrl: imageUrl,
                    size: 60,
                    showName: true,
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Search bar
          TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF101828),
            ),
            decoration: InputDecoration(
              hintText: 'Cari...',
              hintStyle: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF90A1B9),
              ),
              prefixIcon: const Padding(
                padding: EdgeInsets.only(left: 16, right: 12),
                child: Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: Color(0xFF90A1B9),
                ),
              ),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 48,
                minHeight: 20,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              filled: true,
              fillColor: const Color(0xFFF1F5F9),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: Color(0xFFE2E8F0),
                  width: 1.5,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: Color(0xFFE2E8F0),
                  width: 1.5,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: Color(0xFF51A2FF),
                  width: 2,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Section label
          Text(
            isClient ? 'Caregiver' : 'Klien',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF101828),
            ),
          ),
          const SizedBox(height: 12),

          // Relationship cards
          if (filtered.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  _searchQuery.isEmpty
                      ? 'Belum ada relasi yang terhubung'
                      : 'Tidak ditemukan',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ),
            )
          else
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFFE5E7EB),
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  for (int i = 0; i < filtered.length; i++) ...[
                    _buildRelationshipCard(filtered[i], isClient),
                    if (i < filtered.length - 1)
                      const Divider(
                        height: 1,
                        color: Color(0xFFF3F4F6),
                        indent: 16,
                        endIndent: 16,
                      ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRelationshipCard(
    relationship_entity.Relationship relationship,
    bool isClient,
  ) {
    final name = isClient
        ? (relationship.caregiverName ?? 'Caregiver')
        : (relationship.clientName ?? 'Klien');
    final imageUrl = isClient
        ? relationship.caregiverProfilePicture
        : relationship.clientProfilePicture;
    final statusText = relationship.accepted ? 'Terhubung' : 'Menunggu';

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Avatar
          ProfileCaregiverAvatar(
            imageUrl: imageUrl,
            size: 60,
          ),
          const SizedBox(width: 14),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF101828),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  statusText,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF4A5565),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
