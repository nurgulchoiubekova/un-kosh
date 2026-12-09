import 'package:material_ui/material_ui.dart';

import '../data/kyrgyz_phrases_data.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/user_avatar.dart';

/// Profile Screen ("ҮН КОШ — Профиль") matching stitch_design/_8/code.html,
/// including demo/online API mode configuration for seamless FastAPI testing.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.fullName,
    required this.departmentBadge,
    required this.initials,
    required this.submittedCount,
    required this.approvedCount,
    required this.totalPoints,
    required this.needsRerecordCount,
    required this.selectedDialect,
    required this.notificationsEnabled,
    required this.isMockMode,
    required this.currentBaseUrl,
    required this.onOpenMyRecordings,
    required this.onChangeDialect,
    required this.onToggleNotifications,
    required this.onEditProfile,
    this.onSwitchContributor,
    this.onRefresh,
    required this.onConfigureBackend,
    required this.onOpenAboutPlatform,
  });

  final String fullName;
  final String departmentBadge;
  final String initials;
  final int submittedCount;
  final int approvedCount;
  final int totalPoints;
  final int needsRerecordCount;
  final String selectedDialect;
  final bool notificationsEnabled;
  final bool isMockMode;
  final String currentBaseUrl;
  final VoidCallback onOpenMyRecordings;
  final ValueChanged<String> onChangeDialect;
  final ValueChanged<bool> onToggleNotifications;
  final ValueChanged<String> onEditProfile;
  final VoidCallback? onSwitchContributor;
  final Future<void> Function()? onRefresh;
  final void Function({required bool useMockMode, required String baseUrl})
  onConfigureBackend;
  final VoidCallback onOpenAboutPlatform;

  void _showDialectPicker(BuildContext context) {
    const dialects = [
      'Борбордук (Түндүк / Түштүк / Борбордук)',
      'Түндүк диалекти (Бишкек, Чүй, Ысык-Көл, Нарын, Талас)',
      'Түштүк диалекти (Ош, Жалал-Абад, Баткен)',
    ];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radius2xl),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Аймак / Диалект тандоо', style: AppTypography.titleLg),
                const SizedBox(height: 12),
                for (final dialect in dialects)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(dialect, style: AppTypography.bodyMd),
                    trailing: selectedDialect == dialect
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.primary,
                          )
                        : null,
                    onTap: () {
                      onChangeDialect(dialect);
                      Navigator.of(sheetContext).pop();
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showBackendConfigModal(BuildContext context) {
    var tempMock = isMockMode;
    final urlController = TextEditingController(text: currentBaseUrl);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radius2xl),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.viewInsetsOf(context).bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('API Сервер жөндөөлөрү', style: AppTypography.titleLg),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: AppColors.primary,
                    title: Text(
                      'Демо / Оффлайн режим (Mock)',
                      style: AppTypography.bodyMd,
                    ),
                    subtitle: Text(
                      'Өчүрүлсө, REST API серверине түз туташат',
                      style: AppTypography.labelSm,
                    ),
                    value: tempMock,
                    onChanged: (v) => setModalState(() => tempMock = v),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: urlController,
                    decoration: const InputDecoration(
                      labelText: 'API Base URL',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ActionChip(
                        label: const Text('Local FastAPI (127.0.0.1)'),
                        onPressed: () {
                          urlController.text =
                              ApiClient.defaultLocalFastApiBaseUrl;
                        },
                      ),
                      ActionChip(
                        label: const Text('Android Эмулятор (10.0.2.2)'),
                        onPressed: () {
                          urlController.text =
                              ApiClient.androidEmulatorFastApiBaseUrl;
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        onConfigureBackend(
                          useMockMode: tempMock,
                          baseUrl: urlController.text.trim(),
                        );
                        Navigator.of(sheetContext).pop();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                        ),
                      ),
                      child: Text(
                        'Сактоо',
                        style: AppTypography.labelLg.copyWith(
                          color: AppColors.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showEditNameDialog(BuildContext context) {
    final controller = TextEditingController(text: fullName);
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceContainerLowest,
          title: Text('Профилди түзөтүү', style: AppTypography.titleLg),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Аты-жөнүңүз',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Жокко чыгаруу'),
            ),
            FilledButton(
              onPressed: () {
                final trimmed = controller.text.trim();
                if (trimmed.isNotEmpty) {
                  onEditProfile(trimmed);
                }
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Сактоо'),
            ),
          ],
        );
      },
    );
  }

  void _showMicCheckModal(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radius2xl),
        ),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: AppColors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.mic_rounded,
                  size: 28,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 12),
              Text('Микрофон даяр (16 кГц WAV)', style: AppTypography.titleLg),
              const SizedBox(height: 6),
              Text(
                'Айлана-чөйрөдөгү ызы-чуу деңгээли төмөн. Үн жаздыруу үчүн эң сонун шарт!',
                textAlign: TextAlign.center,
                style: AppTypography.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                  ),
                  child: Text(
                    'Жабуу',
                    style: AppTypography.labelLg.copyWith(
                      color: AppColors.onPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final scrollView = SingleChildScrollView(
      primary: false,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.gutterLg,
        AppSpacing.pageMargin,
        28,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Profile Header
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
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                UserAvatar(
                  initials: initials,
                  size: 64,
                  useGradient: true,
                  borderColor: AppColors.primaryContainer,
                  borderWidth: 2,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(fullName, style: AppTypography.titleLg),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusFull,
                          ),
                        ),
                        child: Text(
                          departmentBadge,
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () => _showEditNameDialog(context),
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: AppColors.surfaceContainer,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.gutterLg),

          // 3-Column Key Statistics Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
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
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: _StatColumn(
                      value: '$submittedCount',
                      label: 'Жөнөтүлдү',
                      valueColor: AppColors.onSurface,
                    ),
                  ),
                  const VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: AppColors.surfaceContainer,
                  ),
                  Expanded(
                    child: _StatColumn(
                      value: '$approvedCount',
                      label: 'Кабыл алынды',
                      valueColor: AppColors.primary,
                    ),
                  ),
                  const VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: AppColors.surfaceContainer,
                  ),
                  Expanded(
                    child: _StatColumn(
                      value: formatCommaThousands(totalPoints),
                      label: 'Упай',
                      valueColor: AppColors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.gutterLg),

          // Quick Link Card to "Менин жаздырууларым"
          Material(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            child: InkWell(
              onTap: onOpenMyRecordings,
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0D111827),
                      blurRadius: 12,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusLg,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.library_music_rounded,
                        size: 20,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Менин жаздырууларым',
                            style: AppTypography.labelLg,
                          ),
                          Text('Бардык аудиолор', style: AppTypography.labelSm),
                        ],
                      ),
                    ),
                    if (needsRerecordCount > 0) ...[
                      Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          color: AppColors.errorContainer,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '$needsRerecordCount',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.onErrorContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.gutterLg),

          // Settings List Card
          Container(
            width: double.infinity,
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
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                if (onSwitchContributor != null) ...[
                  _SettingsRow(
                    icon: Icons.badge_outlined,
                    title: 'Катышуучу жана бөлүм',
                    subtitle:
                        '$fullName • ${departmentBadge.split('•').last.trim()}',
                    onTap: onSwitchContributor!,
                  ),
                  const Divider(height: 1, color: AppColors.surfaceContainer),
                ],

                _SettingsRow(
                  icon: Icons.public_rounded,
                  title: 'Аймак / Диалект',
                  subtitle: selectedDialect,
                  onTap: () => _showDialectPicker(context),
                ),
                const Divider(height: 1, color: AppColors.surfaceContainer),

                _SettingsRow(
                  icon: Icons.mic_none_rounded,
                  title: 'Микрофонду текшерүү',
                  onTap: () => _showMicCheckModal(context),
                ),
                const Divider(height: 1, color: AppColors.surfaceContainer),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(
                              Icons.notifications_none_rounded,
                              size: 20,
                              color: AppColors.onSurfaceVariant,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Эскертмелер',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.bodyMd,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () =>
                            onToggleNotifications(!notificationsEnabled),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 140),
                          width: 44,
                          height: 24,
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: notificationsEnabled
                                ? AppColors.primary
                                : AppColors.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusFull,
                            ),
                          ),
                          alignment: notificationsEnabled
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: const BoxDecoration(
                              color: AppColors.onPrimary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.surfaceContainer),

                _SettingsRow(
                  icon: Icons.cloud_sync_outlined,
                  title: 'API Сервер режими',
                  subtitle: isMockMode
                      ? 'Демо режим (Оффлайн Mock)'
                      : 'Online · $currentBaseUrl',
                  onTap: () => _showBackendConfigModal(context),
                ),
                const Divider(height: 1, color: AppColors.surfaceContainer),

                _SettingsRow(
                  icon: Icons.info_outline_rounded,
                  title: 'Платформа тууралуу',
                  onTap: onOpenAboutPlatform,
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (onRefresh == null) return scrollView;
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: onRefresh!,
      child: scrollView,
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({
    required this.value,
    required this.label,
    required this.valueColor,
  });

  final String value;
  final String label;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: AppTypography.headlineMd.copyWith(color: valueColor),
        ),
        const SizedBox(height: 2),
        Text(label, style: AppTypography.labelSm),
      ],
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.onSurfaceVariant),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.bodyMd),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelSm,
                    ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
