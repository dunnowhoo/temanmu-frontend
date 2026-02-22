import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:temanmu/core/constants/_constants.dart';
import 'package:temanmu/core/themes/_themes.dart';
import 'package:temanmu/features/relationship/domain/entities/relationship.dart';
import 'package:temanmu/features/relationship/presentation/cubit/relationship_cubit.dart';
import 'package:temanmu/features/relationship/presentation/widgets/relationship_background.dart';
import 'package:temanmu/features/relationship/presentation/widgets/relationship_request_card.dart';
import 'package:temanmu/features/relationship/presentation/widgets/relationship_search_bar.dart';
import 'package:temanmu/features/relationship/presentation/widgets/relationship_section_group.dart';
import 'package:temanmu/services/depedencies/di.dart';
import 'package:temanmu/services/shared_preference_service.dart';
import 'package:temanmu/services/toast_service.dart';

class PermintaanPage extends StatefulWidget {
  const PermintaanPage({super.key});

  @override
  State<PermintaanPage> createState() => _PermintaanPageState();
}

class _PermintaanPageState extends State<PermintaanPage> {
  late RelationshipCubit _cubit;
  final TextEditingController _searchController = TextEditingController();
  String? _userRole;

  @override
  void initState() {
    super.initState();
    _cubit = get<RelationshipCubit>();
    _determineUserRole();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cubit.loadPendingReceivedRelationships();
    });
  }

  void _determineUserRole() {
    final roles = SharedPreferencesService.getStringList(PreferencesKeys.roles);
    if (roles != null) {
      if (roles.contains('CLIENT') || roles.contains('ROLE_CLIENT')) {
        _userRole = 'CLIENT';
      } else if (roles.contains('CAREGIVER') ||
          roles.contains('ROLE_CAREGIVER')) {
        _userRole = 'CAREGIVER';
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Relationship> _filter(List<Relationship> all) {
    final query = _searchController.text.toLowerCase().trim();
    if (query.isEmpty) return all;
    return all.where((r) {
      final isCaregiver = _userRole == 'CAREGIVER';
      final name = (isCaregiver ? r.clientName : r.caregiverName) ?? '';
      return name.toLowerCase().contains(query);
    }).toList();
  }

  Map<String, List<Relationship>> _groupByTime(List<Relationship> items) {
    final now = DateTime.now();
    final last7 = now.subtract(const Duration(days: 7));
    final last30 = now.subtract(const Duration(days: 30));

    final groups = <String, List<Relationship>>{
      'Last 7 Days': [],
      'Last 30 Days': [],
      'Lebih Lama': [],
    };

    for (final r in items) {
      if (r.createdAt.isAfter(last7)) {
        groups['Last 7 Days']!.add(r);
      } else if (r.createdAt.isAfter(last30)) {
        groups['Last 30 Days']!.add(r);
      } else {
        groups['Lebih Lama']!.add(r);
      }
    }

    groups.removeWhere((_, v) => v.isEmpty);
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocListener<RelationshipCubit, RelationshipState>(
        listener: (context, state) {
          if (state.status == RelationshipCubitStatus.error &&
              state.errorMessage != null) {
            ToastService.show(context, state.errorMessage!);
          }
        },
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: RelationshipBackground(
            child: SafeArea(
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Back button (left)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.8),
                                borderRadius: BorderRadius.circular(100),
                              ),
                              child: const Icon(
                                Icons.chevron_left_rounded,
                                size: 24,
                                color: Color(0xFF101828),
                              ),
                            ),
                          ),
                        ),
                        // Title (centered)
                        Text(
                          'Permintaan',
                          style: FontTheme.textMedium,
                          textAlign: TextAlign.center,
                        ),
                        // Placeholder right (opacity 0 to balance layout)
                        Align(
                          alignment: Alignment.centerRight,
                          child: Opacity(
                            opacity: 0,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(100),
                              ),
                              child: const Icon(Icons.chevron_left_rounded,
                                  size: 24),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Content
                  Expanded(
                    child: BlocBuilder<RelationshipCubit, RelationshipState>(
                      builder: (context, state) {
                        if (state.status == RelationshipCubitStatus.loading &&
                            state.pendingReceivedRelationships.isEmpty) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF51A2FF),
                            ),
                          );
                        }

                        final filtered =
                            _filter(state.pendingReceivedRelationships);
                        final grouped = _groupByTime(filtered);

                        return SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Search bar
                              RelationshipSearchBar(
                                controller: _searchController,
                                hintText: 'Search',
                                onChanged: (_) => setState(() {}),
                              ),
                              const SizedBox(height: 16),

                              if (filtered.isEmpty)
                                Center(
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 48),
                                    child: Column(
                                      children: [
                                        Icon(
                                          PhosphorIcons.bell(),
                                          size: 64,
                                          color: const Color(0xFF90A1B9),
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          'Tidak ada permintaan masuk',
                                          style: FontTheme.textMedium.copyWith(
                                            color: const Color(0xFF90A1B9),
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              else
                                ...grouped.entries.map((entry) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      RelationshipSectionGroup(
                                        title: entry.key,
                                        children: entry.value.map((r) {
                                          final isCaregiver =
                                              _userRole == 'CAREGIVER';
                                          final name = isCaregiver
                                              ? (r.clientName ?? 'Klien')
                                              : (r.caregiverName ??
                                                  'Caregiver');
                                          final role = isCaregiver
                                              ? 'Klien'
                                              : 'Caregiver';
                                          final imageUrl = isCaregiver
                                              ? r.clientProfilePicture
                                              : r.caregiverProfilePicture;
                                          return RelationshipRequestCard(
                                            name: name,
                                            role: role,
                                            imageUrl: imageUrl,
                                            onAccept: () =>
                                                _acceptRelationship(r.id),
                                            onReject: () =>
                                                _showRejectDialog(r.id),
                                          );
                                        }).toList(),
                                      ),
                                      const SizedBox(height: 16),
                                    ],
                                  );
                                }),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _acceptRelationship(String id) {
    _cubit.acceptRelationship(id).then((_) {
      _cubit.loadPendingReceivedRelationships();
    });
  }

  void _showRejectDialog(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Tolak Permintaan', style: FontTheme.bodyBold),
        content: Text(
          'Apakah Anda yakin ingin menolak permintaan ini?',
          style: FontTheme.textRegular,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Batal', style: FontTheme.textSemiBold),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _cubit.rejectRelationship(id).then((_) {
                _cubit.loadPendingReceivedRelationships();
              });
            },
            child: Text(
              'Ya, Tolak',
              style: FontTheme.textSemiBold.copyWith(
                color: const Color(0xFFFF6467),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
