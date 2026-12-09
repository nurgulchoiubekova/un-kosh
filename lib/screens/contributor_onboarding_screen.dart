import 'package:material_ui/material_ui.dart';

import '../models/voice_models.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/brand_logo_illustration.dart';

/// Contributor Login / Onboarding & Voice AI Consent Screen.
/// Collects `user_name`, `department`, and `region` matching `un_kosh_backend`
/// (`/admin` leaderboard & contributor stats) + mandatory voice dataset consent.
class ContributorOnboardingScreen extends StatefulWidget {
  const ContributorOnboardingScreen({
    super.key,
    required this.onComplete,
    this.initialProfile,
    this.showCloseButton = false,
  });

  final ValueChanged<ContributorProfileConfig> onComplete;
  final ContributorProfileConfig? initialProfile;
  final bool showCloseButton;

  static const List<String> mbankDepartments = <String>[
    'Маалыматтарды анализдөө бөлүмү',
    'Санариптик банкинг бөлүмү',
    'Жасалма интеллект жана R&D',
    'Кардарларды тейлөө борбору',
    'Киберкоопсуздук бөлүмү',
    'Маркетинг жана продукт',
    'Филиалдык тармак',
  ];

  static const List<(String label, String regionCode)> dialectOptions =
      <(String, String)>[
        ('Борбордук (Бишкек, Чүй)', 'Бишкек'),
        ('Түндүк (Ысык-Көл, Нарын, Талас)', 'Түндүк'),
        ('Түштүк (Ош, Жалал-Абад, Баткен)', 'Түштүк'),
      ];

  @override
  State<ContributorOnboardingScreen> createState() =>
      _ContributorOnboardingScreenState();
}

class _ContributorOnboardingScreenState
    extends State<ContributorOnboardingScreen> {
  late final TextEditingController _nameController = TextEditingController(
    text: widget.initialProfile?.fullName ?? '',
  );

  late String _selectedDepartment =
      widget.initialProfile?.department ??
      ContributorOnboardingScreen.mbankDepartments.first;

  late int _selectedDialectIndex = _resolveInitialDialectIndex();
  late bool _consentChecked = widget.initialProfile?.consentAccepted ?? false;
  String? _validationError;

  int _resolveInitialDialectIndex() {
    final initialRegion = widget.initialProfile?.regionCode;
    if (initialRegion == null) return 0;
    final idx = ContributorOnboardingScreen.dialectOptions.indexWhere(
      (item) => item.$2 == initialRegion || item.$1 == initialRegion,
    );
    return idx >= 0 ? idx : 0;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    final trimmedName = _nameController.text.trim();
    if (trimmedName.length < 2) {
      setState(() {
        _validationError = 'Сураныч, аты-жөнүңүздү толук жазыңыз.';
      });
      return;
    }
    if (!_consentChecked) {
      setState(() {
        _validationError = 'Улантуу үчүн үн маалыматтарын чогултууга макулдук белгисин коюңуз.';
      });
      return;
    }

    final dialect =
        ContributorOnboardingScreen.dialectOptions[_selectedDialectIndex];
    widget.onComplete(
      ContributorProfileConfig(
        fullName: trimmedName,
        department: _selectedDepartment,
        dialectLabel: dialect.$1,
        regionCode: dialect.$2,
        consentAccepted: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canSubmit =
        _nameController.text.trim().length >= 2 && _consentChecked;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: SafeArea(
            child: SingleChildScrollView(
              primary: false,
              padding: const EdgeInsets.all(AppSpacing.gutterXl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const UnKoshBrandEmblem(size: 42),
                      const SizedBox(width: AppSpacing.gutterMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Катышуучунун профили',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.titleLg,
                            ),
                            Text(
                              'MBANK · ҮН КОШ датасет платформасы',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.labelSm,
                            ),
                          ],
                        ),
                      ),
                      if (widget.showCloseButton)
                        IconButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(Icons.close_rounded),
                          tooltip: 'Жабуу',
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.gutterXl),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0D111827),
                          blurRadius: 12,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Өзүңүз тууралуу кыскача маалымат',
                          style: AppTypography.titleMd,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Бул маалыматтар Админ-панелдеги катышуучулар жана бөлүмдөр рейтингин так эсептөө үчүн колдонулат.',
                          style: AppTypography.bodyMd.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 18),

                        Text('Аты-жөнүңүз', style: AppTypography.labelMd),
                        const SizedBox(height: 6),
                        TextField(
                          key: const Key('onboarding_name_input'),
                          controller: _nameController,
                          textCapitalization: TextCapitalization.words,
                          onChanged: (_) {
                            if (_validationError != null) {
                              setState(() => _validationError = null);
                            } else {
                              setState(() {});
                            }
                          },
                          decoration: InputDecoration(
                            hintText: 'Мисалы: Нургуль Чоюбекова',
                            filled: true,
                            fillColor: AppColors.surfaceContainerLow,
                            prefixIcon: const Icon(
                              Icons.person_outline_rounded,
                              size: 20,
                              color: AppColors.primary,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 13,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusMd,
                              ),
                              borderSide: const BorderSide(
                                color: AppColors.outlineVariant,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusMd,
                              ),
                              borderSide: const BorderSide(
                                color: AppColors.outlineVariant,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusMd,
                              ),
                              borderSide: const BorderSide(
                                color: AppColors.primary,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),
                        Text('MBANK бөлүмүңүз', style: AppTypography.labelMd),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: ContributorOnboardingScreen.mbankDepartments
                              .map((dept) {
                                final isSelected = dept == _selectedDepartment;
                                return ChoiceChip(
                                  label: Text(
                                    dept,
                                    style: AppTypography.labelSm.copyWith(
                                      color: isSelected
                                          ? AppColors.onPrimaryContainer
                                          : AppColors.onSurfaceVariant,
                                    ),
                                  ),
                                  selected: isSelected,
                                  selectedColor: AppColors.primaryContainer,
                                  backgroundColor:
                                      AppColors.surfaceContainerLow,
                                  checkmarkColor: AppColors.primary,
                                  side: BorderSide(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.outlineVariant,
                                  ),
                                  onSelected: (_) {
                                    setState(() => _selectedDepartment = dept);
                                  },
                                );
                              })
                              .toList(),
                        ),

                        const SizedBox(height: 16),
                        Text('Аймак / Диалект', style: AppTypography.labelMd),
                        const SizedBox(height: 8),
                        for (
                          var i = 0;
                          i < ContributorOnboardingScreen.dialectOptions.length;
                          i++
                        ) ...[
                          if (i > 0) const SizedBox(height: 8),
                          _DialectOptionTile(
                            title: ContributorOnboardingScreen
                                .dialectOptions[i]
                                .$1,
                            isSelected: _selectedDialectIndex == i,
                            onTap: () =>
                                setState(() => _selectedDialectIndex = i),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.gutterLg),

                  // Voice Data Consent Card
                  InkWell(
                    key: const Key('onboarding_consent_tile'),
                    onTap: () {
                      setState(() {
                        _consentChecked = !_consentChecked;
                        _validationError = null;
                      });
                    },
                    borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _consentChecked
                            ? AppColors.primaryContainer
                            : AppColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusXl,
                        ),
                        border: Border.all(
                          color: _consentChecked
                              ? AppColors.primary
                              : AppColors.outlineVariant,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            _consentChecked
                                ? Icons.check_box_rounded
                                : Icons.check_box_outline_blank_rounded,
                            color: _consentChecked
                                ? AppColors.primary
                                : AppColors.onSurfaceVariant,
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Мен өз үн жаздырууларымды MBANKтын кыргыз тилиндеги STT жана TTS жасалма интеллект моделдерин окутуу үчүн чогултууга жана иштетүүгө макулдугумду берем.',
                              style: AppTypography.bodyMd.copyWith(
                                color: _consentChecked
                                    ? AppColors.onPrimaryContainer
                                    : AppColors.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (_validationError != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _validationError!,
                      style: AppTypography.labelMd.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ],

                  const SizedBox(height: AppSpacing.gutterXl),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const Key('onboarding_continue_button'),
                      onPressed: _handleSubmit,
                      style: FilledButton.styleFrom(
                        backgroundColor: canSubmit
                            ? AppColors.primary
                            : AppColors.primary.withValues(alpha: 0.55),
                        foregroundColor: AppColors.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusLg,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.arrow_forward_rounded, size: 20),
                      label: Text(
                        'Платформага кирүү',
                        style: AppTypography.labelLg.copyWith(
                          color: AppColors.onPrimary,
                        ),
                      ),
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
}

class _DialectOptionTile extends StatelessWidget {
  const _DialectOptionTile({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryContainer
              : AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.outlineVariant,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: 18,
              color: isSelected
                  ? AppColors.primary
                  : AppColors.onSurfaceVariant,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: AppTypography.bodyMd.copyWith(
                  color: isSelected
                      ? AppColors.onPrimaryContainer
                      : AppColors.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
