import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:temanmu/core/constants/_constants.dart';
import 'package:temanmu/core/themes/_themes.dart';
import 'package:temanmu/features/relationship/domain/entities/relationship.dart';
import 'package:temanmu/features/relationship/presentation/cubit/relationship_cubit.dart';
import 'package:temanmu/features/relationship/presentation/pages/permintaan_page.dart';
import 'package:temanmu/features/relationship/presentation/widgets/relationship_person_card.dart';
import 'package:temanmu/features/relationship/presentation/widgets/relationship_search_bar.dart';
import 'package:temanmu/features/relationship/presentation/widgets/relationship_search_result_card.dart';
import 'package:temanmu/features/relationship/presentation/widgets/relationship_section_group.dart';
import 'package:temanmu/features/relationship/presentation/widgets/relationship_background.dart';
import 'package:temanmu/features/relationship/presentation/widgets/relationship_tab_bar.dart';
import 'package:temanmu/services/depedencies/di.dart';
import 'package:temanmu/services/shared_preference_service.dart';
import 'package:temanmu/services/toast_service.dart';
import 'package:intl/intl.dart';

class RelationshipPage extends StatefulWidget {
  const RelationshipPage({super.key});

  @override
  State<RelationshipPage> createState() => _RelationshipPageState();
}

class _RelationshipPageState extends State<RelationshipPage> {
  late RelationshipCubit _cubit;

  // 0 = Terhubung | 1 = Menunggu | 2 = Cari
  int _selectedTabIndex = 0;

  final TextEditingController _terhubungSearch = TextEditingController();
  final TextEditingController _menungguSearch = TextEditingController();
  final TextEditingController _cariSearch = TextEditingController();

  String? _userRole;

  @override
  void initState() {
    super.initState();
    _cubit = get<RelationshipCubit>();
    _determineUserRole();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cubit.loadAllRelationships();
      _cubit.searchPotentialRelationships(_searchRole);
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
    _terhubungSearch.dispose();
    _menungguSearch.dispose();
    _cariSearch.dispose();
    super.dispose();
  }

  String get _searchRole => _userRole == 'CLIENT' ? 'CAREGIVER' : 'CLIENT';

  String _personName(Relationship r) {
    final isCaregiver = _userRole == 'CAREGIVER';
    return (isCaregiver ? r.clientName : r.caregiverName) ?? 'Unknown';
  }

  String _personRole(Relationship r) {
    return _userRole == 'CAREGIVER' ? 'Klien' : 'Caregiver';
  }

  String? _personProfilePicture(Relationship r) {
    final isCaregiver = _userRole == 'CAREGIVER';
    return isCaregiver ? r.clientProfilePicture : r.caregiverProfilePicture;
  }

  List<Relationship> _filterRelationships(
    List<Relationship> all,
    String query,
  ) {
    final q = query.toLowerCase().trim();
    if (q.isEmpty) return all;
    return all
        .where((r) => _personName(r).toLowerCase().contains(q))
        .toList();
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

  void _openPermintaan() {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => BlocProvider.value(
              value: _cubit,
              child: const PermintaanPage(),
            ),
          ),
        )
        .then((_) => _cubit.loadPendingReceivedRelationships());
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
                  _buildHeader(),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: RelationshipTabBar(
                      selectedIndex: _selectedTabIndex,
                      onTabChanged: (index) {
                        setState(() => _selectedTabIndex = index);
                        if (index == 2) {
                          _cubit.searchPotentialRelationships(
                            _searchRole,
                            keyword: _cariSearch.text.isEmpty
                                ? null
                                : _cariSearch.text,
                          );
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: IndexedStack(
                      index: _selectedTabIndex,
                      children: [
                        _buildTerhubungTab(),
                        _buildMenungguTab(),
                        _buildCariTab(),
                      ],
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

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: Opacity(
              opacity: 0,
              child: SizedBox(width: 40, height: 40),
            ),
          ),
          Text(
            'Kelola Relasi',
            style: FontTheme.textMedium,
            textAlign: TextAlign.center,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: BlocBuilder<RelationshipCubit, RelationshipState>(
              builder: (context, state) {
                final hasPending =
                    state.pendingReceivedRelationships.isNotEmpty;
                return GestureDetector(
                  onTap: _openPermintaan,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(40),
                          gradient: const LinearGradient(
                            begin: Alignment(0.23, 0.97),
                            end: Alignment(-0.23, -0.97),
                            colors: [
                              Color(0xFFDFF2FE),
                              Color(0xFF51A2FF),
                            ],
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            PhosphorIcons.userPlus(),
                            size: 20,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      if (hasPending)
                        Positioned(
                          top: -2,
                          right: -2,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFF6467),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTerhubungTab() {
    return BlocBuilder<RelationshipCubit, RelationshipState>(
      builder: (context, state) {
        if (state.status == RelationshipCubitStatus.loading &&
            state.acceptedRelationships.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF51A2FF)),
          );
        }

        final filtered = _filterRelationships(
          state.acceptedRelationships,
          _terhubungSearch.text,
        );
        final grouped = _groupByTime(filtered);

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RelationshipSearchBar(
                controller: _terhubungSearch,
                hintText: 'Search',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              if (filtered.isEmpty)
                _buildEmptyState(
                  icon: PhosphorIcons.users(),
                  message: 'Belum ada relasi yang terhubung',
                )
              else
                ...grouped.entries.map((entry) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RelationshipSectionGroup(
                        title: entry.key,
                        children: entry.value
                            .map(
                              (r) => RelationshipPersonCard(
                                name: _personName(r),
                                role: _personRole(r),
                                imageUrl: _personProfilePicture(r),
                                subtitle:
                                    'Terhubung sejak ${DateFormat('dd MMMM yyyy', 'id').format(r.createdAt)}',
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 16),
                    ],
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMenungguTab() {
    return BlocBuilder<RelationshipCubit, RelationshipState>(
      builder: (context, state) {
        if (state.status == RelationshipCubitStatus.loading &&
            state.pendingSentRelationships.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF51A2FF)),
          );
        }

        final filtered = _filterRelationships(
          state.pendingSentRelationships,
          _menungguSearch.text,
        );
        final grouped = _groupByTime(filtered);

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RelationshipSearchBar(
                controller: _menungguSearch,
                hintText: 'Search',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              if (filtered.isEmpty)
                _buildEmptyState(
                  icon: PhosphorIcons.clock(),
                  message: 'Tidak ada permintaan yang dikirim',
                )
              else
                ...grouped.entries.map((entry) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RelationshipSectionGroup(
                        title: entry.key,
                        children: entry.value
                            .map(
                              (r) => RelationshipPersonCard(
                                name: _personName(r),
                                role: _personRole(r),
                                imageUrl: _personProfilePicture(r),
                                subtitle: 'Menunggu',
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 16),
                    ],
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCariTab() {
    return BlocBuilder<RelationshipCubit, RelationshipState>(
      builder: (context, state) {
        final isLoading = state.status == RelationshipCubitStatus.loading;
        final results = state.potentialRelationships;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RelationshipSearchBar(
                controller: _cariSearch,
                hintText:
                    'Cari ${_userRole == 'CLIENT' ? 'caregiver' : 'klien'}...',
                onChanged: (value) {
                  setState(() {});
                  _cubit.searchPotentialRelationships(
                    _searchRole,
                    keyword: value.isEmpty ? null : value,
                  );
                },
                onSubmitted: (value) {
                  _cubit.searchPotentialRelationships(
                    _searchRole,
                    keyword: value.isEmpty ? null : value,
                  );
                },
              ),
              const SizedBox(height: 16),
              if (isLoading && results.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.only(top: 48),
                    child:
                        CircularProgressIndicator(color: Color(0xFF51A2FF)),
                  ),
                )
              else if (results.isEmpty)
                _buildEmptyState(
                  icon: PhosphorIcons.magnifyingGlass(),
                  message: _cariSearch.text.isEmpty
                      ? 'Mulai mencari untuk menemukan ${_userRole == 'CLIENT' ? 'caregiver' : 'klien'}'
                      : 'Tidak ada hasil ditemukan',
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.05),
                      width: 0.5,
                    ),
                  ),
                  child: Column(
                    children: List.generate(results.length, (index) {
                      final p = results[index];
                      // CLIENT can only have one caregiver relationship at a time
                      // (backend blocks even pending ones via existsByClientId)
                      final alreadyHasRelationship = _userRole == 'CLIENT' &&
                          (state.pendingSentRelationships.isNotEmpty ||
                              state.acceptedRelationships.isNotEmpty);
                      final canAdd =
                          p.relationshipStatus == RelationshipStatus.none &&
                          !alreadyHasRelationship;
                      return Column(
                        children: [
                          RelationshipSearchResultCard(
                            name: p.name,
                            role:
                                _userRole == 'CLIENT' ? 'Caregiver' : 'Klien',
                            imageUrl: p.profilePicture,
                            onAddPressed:
                                canAdd ? () => _createRelationship(p.userId) : null,
                          ),
                          if (index < results.length - 1)
                            const SizedBox(height: 10),
                        ],
                      );
                    }),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String message,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: const Color(0xFF90A1B9)),
            const SizedBox(height: 16),
            Text(
              message,
              style: FontTheme.textMedium
                  .copyWith(color: const Color(0xFF90A1B9)),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _createRelationship(String targetId) {
    _cubit.createRelationship(targetId).then((_) {
      _cubit.loadPendingSentRelationships();
      _cubit.searchPotentialRelationships(
        _searchRole,
        keyword: _cariSearch.text.isEmpty ? null : _cariSearch.text,
      );
    });
  }
}
