import 'package:material_ui/material_ui.dart';

import '../models/voice_models.dart';
import '../repositories/voice_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/leaderboard_podium.dart';

/// Leaderboard Screen ("ҮН КОШ — Рейтинг") matching stitch_design/_5/code.html,
/// fetching rankings dynamically via [VoiceRepository] / `ApiService.fetchLeaderboard`.
class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({
    super.key,
    required this.repository,
    required this.userRank,
    required this.userRecordingsCount,
    required this.userPoints,
    required this.userInitials,
    this.syncRevision = 0,
    this.onRefreshStats,
  });

  final VoiceRepository repository;
  final int userRank;
  final int userRecordingsCount;
  final int userPoints;
  final String userInitials;
  final int syncRevision;
  final Future<void> Function()? onRefreshStats;

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  static const List<(String label, String apiPeriod)> _tabs = [
    ('Апталык', 'weekly'),
    ('Айлык', 'monthly'),
    ('Бөлүмдөр', 'departments'),
  ];

  int _selectedTabIndex = 0;
  List<LeaderboardEntry> _entries = const <LeaderboardEntry>[];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadLeaderboard(0);
  }

  @override
  void didUpdateWidget(covariant LeaderboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.syncRevision != widget.syncRevision) {
      _loadLeaderboard(_selectedTabIndex);
    }
  }

  Future<void> _loadLeaderboard(
    int tabIndex, {
    bool showSnackBarOnError = false,
  }) async {
    final period = _tabs[tabIndex].$2;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final fetched = await widget.repository.getLeaderboard(period);
      if (!mounted || tabIndex != _selectedTabIndex) return;
      setState(() {
        _entries = fetched;
        _isLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted || tabIndex != _selectedTabIndex) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error.messageKy;
      });
      if (showSnackBarOnError) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.messageKy)));
      }
    } catch (error) {
      if (!mounted || tabIndex != _selectedTabIndex) return;
      const msg = 'Рейтингди жүктөө мүмкүн болгон жок.';
      setState(() {
        _isLoading = false;
        _errorMessage = msg;
      });
      if (showSnackBarOnError) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$msg ($error)')));
      }
    }
  }

  void _onSelectTab(int index) {
    if (_selectedTabIndex == index) return;
    setState(() => _selectedTabIndex = index);
    _loadLeaderboard(index, showSnackBarOnError: true);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            await _loadLeaderboard(
              _selectedTabIndex,
              showSnackBarOnError: true,
            );
            if (widget.onRefreshStats != null) {
              await widget.onRefreshStats!();
            }
          },
          child: SingleChildScrollView(
            primary: false,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageMargin,
              AppSpacing.gutterLg,
              AppSpacing.pageMargin,
              100,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Page Header
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Рейтинг',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.headlineLg,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Топ-10 катышуучу',
                      style: AppTypography.labelMd.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.gutterMd),

                // Segmented Tab Bar ("Апталык" | "Айлык" | "Бөлүмдөр")
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Row(
                    children: List.generate(_tabs.length, (index) {
                      final isSelected = index == _selectedTabIndex;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => _onSelectTab(index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 140),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.surfaceContainerLowest
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusSm,
                              ),
                              boxShadow: isSelected
                                  ? const [
                                      BoxShadow(
                                        color: Color(0x12111827),
                                        blurRadius: 4,
                                        offset: Offset(0, 1),
                                      ),
                                    ]
                                  : null,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              _tabs[index].$1,
                              style: AppTypography.labelMd.copyWith(
                                color: isSelected
                                    ? AppColors.onSurface
                                    : AppColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                const SizedBox(height: AppSpacing.gutterLg),

                _buildContent(),
              ],
            ),
          ),
        ),

        // Sticky Highlighted Current User Card (Rank 5)
        Positioned(
          left: AppSpacing.pageMargin,
          right: AppSpacing.pageMargin,
          bottom: 10,
          child: StickyCurrentUserRankCard(
            rank: widget.userRank,
            recordingsCount: widget.userRecordingsCount,
            points: widget.userPoints,
            userInitials: widget.userInitials,
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 60),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (_errorMessage != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 34,
              color: AppColors.error,
            ),
            const SizedBox(height: 12),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMd,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => _loadLeaderboard(
                _selectedTabIndex,
                showSnackBarOnError: true,
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Кайра жүктөө'),
            ),
          ],
        ),
      );
    }

    if (_entries.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.emoji_events_outlined,
              size: 36,
              color: AppColors.primary,
            ),
            const SizedBox(height: 12),
            Text(
              'Азырынча рейтингде катышуучулар жок.\nБиринчи болуп үн жаздырып, 1-орунга чыгыңыз!',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMd.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    final first = _entries[0];
    final second = _entries.length > 1 ? _entries[1] : null;
    final third = _entries.length > 2 ? _entries[2] : null;
    final rest = _entries.length > 3
        ? _entries.skip(3).toList()
        : const <LeaderboardEntry>[];

    return Column(
      children: [
        LeaderboardPodiumCard(first: first, second: second, third: third),
        if (rest.isNotEmpty) const SizedBox(height: AppSpacing.gutterLg),
        for (var i = 0; i < rest.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.gutterSm),
          LeaderboardContributorTile(entry: rest[i]),
        ],
      ],
    );
  }
}
