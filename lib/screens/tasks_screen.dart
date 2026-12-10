import 'package:material_ui/material_ui.dart';

import '../models/voice_models.dart';
import '../repositories/voice_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Tasks Tab Screen ("Тапшырмалар") fetching STT and TTS Kyrgyz banking prompts
/// via [VoiceRepository] / `ApiService.fetchPrompts`.
class TasksScreen extends StatefulWidget {
  const TasksScreen({
    super.key,
    required this.initialCategory,
    required this.repository,
    required this.recordedPhraseIds,
    required this.onStartStudio,
    this.onCategoryChanged,
    this.isMockMode,
    this.baseUrl,
  });

  final VoiceTaskCategory initialCategory;
  final VoiceRepository repository;
  final Set<String> recordedPhraseIds;
  final void Function(VoiceTaskCategory category, int initialIndex)
  onStartStudio;
  final ValueChanged<VoiceTaskCategory>? onCategoryChanged;
  final bool? isMockMode;
  final String? baseUrl;

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final ScrollController _scrollController = ScrollController();
  late VoiceTaskCategory _selectedCategory = widget.initialCategory;
  List<VoicePhrase> _phrases = const <VoicePhrase>[];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchCategoryPrompts(_selectedCategory);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant TasksScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final backendChanged =
        oldWidget.isMockMode != widget.isMockMode ||
        oldWidget.baseUrl != widget.baseUrl;
    if (oldWidget.initialCategory != widget.initialCategory &&
        widget.initialCategory != _selectedCategory) {
      _selectedCategory = widget.initialCategory;
      _fetchCategoryPrompts(_selectedCategory, forceRefresh: backendChanged);
    } else if (backendChanged) {
      _fetchCategoryPrompts(_selectedCategory, forceRefresh: true);
    }
  }

  Future<void> _fetchCategoryPrompts(
    VoiceTaskCategory category, {
    bool forceRefresh = false,
    bool showSnackBarOnError = false,
  }) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await widget.repository.getPrompts(
        category,
        forceRefresh: forceRefresh,
      );
      if (!mounted || category != _selectedCategory) return;
      setState(() {
        _phrases = list;
        _isLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted || category != _selectedCategory) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error.messageKy;
      });
      if (showSnackBarOnError) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.messageKy)));
      }
    } catch (error) {
      if (!mounted || category != _selectedCategory) return;
      const msg = 'Тапшырмаларды жүктөө мүмкүн болгон жок.';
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

  void _selectCategory(VoiceTaskCategory category) {
    if (_selectedCategory == category) return;
    setState(() => _selectedCategory = category);
    widget.onCategoryChanged?.call(category);
    _fetchCategoryPrompts(category, showSnackBarOnError: true);
  }

  @override
  Widget build(BuildContext context) {
    final completedInCategory = _phrases
        .where((p) => widget.recordedPhraseIds.contains(p.id))
        .length;

    final isLiveBackend = !(widget.isMockMode ?? widget.repository.isMockMode);

    return Scrollbar(
      controller: _scrollController,
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => _fetchCategoryPrompts(
          _selectedCategory,
          forceRefresh: true,
          showSnackBarOnError: true,
        ),
        child: ListView(
          key: const Key('tasks_scroll_view'),
          controller: _scrollController,
          primary: false,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            AppSpacing.gutterLg,
            AppSpacing.pageMargin,
            28,
          ),
          children: [
            // Header
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Тапшырмалар',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.headlineLg,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                  ),
                  child: Text(
                    _isLoading
                        ? 'Жүктөлүүдө...'
                        : '$completedInCategory / ${_phrases.length} окулду',
                    style: AppTypography.labelMd.copyWith(
                      color: AppColors.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.gutterMd),

            // Segmented 3-Tab Category Selector: STT | TTS | Мурас (Интервью)
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Row(
                children: VoiceTaskCategory.values.map((category) {
                  final isSelected = category == _selectedCategory;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => _selectCategory(category),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        padding: const EdgeInsets.symmetric(
                          vertical: 9,
                          horizontal: 5,
                        ),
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
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              category.icon,
                              size: 14,
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                category.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.labelSm.copyWith(
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  color: isSelected
                                      ? AppColors.onSurface
                                      : AppColors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: AppSpacing.gutterLg),

            // Featured Studio Launch Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: AppColors.bannerGradient,
                borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33009C4D),
                    blurRadius: 16,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusFull,
                            ),
                          ),
                          child: Text(
                            _selectedCategory.studioBadgeLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.onPrimary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '+${_selectedCategory.pointsPerItem} упай / жазуу',
                        style: AppTypography.monoSm.copyWith(
                          color: AppColors.mbankGold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    switch (_selectedCategory) {
                      VoiceTaskCategory.stt =>
                        'MBANK үн буйруктары жана банктык кыска сүйлөмдөр',
                      VoiceTaskCategory.tts => 'Кыргызча жасалма интеллект синтези үчүн банктык тексттер',
                      VoiceTaskCategory.interview => 'Чоң эне, чоң аталардын нукура кебин жана баалуу эскерүүлөрүн 3 мүнөткө чейин жаздырыңыз',
                    },
                    style: AppTypography.titleMd.copyWith(
                      color: AppColors.onPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _phrases.isEmpty
                          ? null
                          : () {
                              final nextIndex = _phrases.indexWhere(
                                (p) => !widget.recordedPhraseIds.contains(p.id),
                              );
                              widget.onStartStudio(
                                _selectedCategory,
                                nextIndex >= 0 ? nextIndex : 0,
                              );
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.surfaceContainerLowest,
                        foregroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.mic_rounded, size: 20),
                      label: Text(
                        'Үн жаздыруу студиясын ачуу',
                        style: AppTypography.labelLg.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.gutterLg),

            if (_isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 36),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              )
            else if (_errorMessage != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                ),
                child: Column(
                  children: [
                    Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMd,
                    ),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: () => _fetchCategoryPrompts(
                        _selectedCategory,
                        forceRefresh: true,
                        showSnackBarOnError: true,
                      ),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Кайра жүктөө'),
                    ),
                  ],
                ),
              )
            else ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      switch (_selectedCategory) {
                        VoiceTaskCategory.stt =>
                          'Банктык сүйлөмдөр тизмеси (${_phrases.length})',
                        VoiceTaskCategory.tts =>
                          'Окуу тексттеринин тизмеси (${_phrases.length})',
                        VoiceTaskCategory.interview =>
                          'Мурас маек суроолору (${_phrases.length})',
                      },
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleMd,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isLiveBackend
                          ? AppColors.primaryContainer
                          : AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusFull,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isLiveBackend
                              ? Icons.cloud_done_rounded
                              : Icons.offline_bolt_rounded,
                          size: 13,
                          color: isLiveBackend
                              ? AppColors.primary
                              : AppColors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isLiveBackend ? 'Серверден' : 'Демо режим',
                          style: AppTypography.labelSm.copyWith(
                            color: isLiveBackend
                                ? AppColors.onPrimaryContainer
                                : AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Серверден жаңыртуу',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _fetchCategoryPrompts(
                      _selectedCategory,
                      forceRefresh: true,
                      showSnackBarOnError: true,
                    ),
                    icon: const Icon(
                      Icons.refresh_rounded,
                      size: 19,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.gutterMd),
              for (var i = 0; i < _phrases.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.gutterMd),
                _PhrasePromptTile(
                  index: i + 1,
                  phrase: _phrases[i],
                  isCompleted: widget.recordedPhraseIds.contains(
                    _phrases[i].id,
                  ),
                  onTap: () => widget.onStartStudio(_selectedCategory, i),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _PhrasePromptTile extends StatelessWidget {
  const _PhrasePromptTile({
    required this.index,
    required this.phrase,
    required this.isCompleted,
    required this.onTap,
  });

  final int index;
  final VoicePhrase phrase;
  final bool isCompleted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A111827),
                blurRadius: 10,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusFull,
                        ),
                      ),
                      child: Text(
                        '#$index · ${phrase.topicTag}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.onSurface,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (isCompleted)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusFull,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 13,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Жазылды',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Text(
                      '+${phrase.points} упай',
                      style: AppTypography.monoSm.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(phrase.quotedText, style: AppTypography.bodyLg),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Icon(
                    Icons.mic_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isCompleted ? 'Кайра окуу' : 'Жаздыруу',
                    style: AppTypography.labelMd.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
