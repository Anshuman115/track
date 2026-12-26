import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/trace_theme.dart';
import '../../../ai/track_parse_mode.dart';
import '../../../core/feedback/trace_feedback.dart';
import '../../../core/widgets/trace_loading.dart';
import '../../../core/widgets/trace_nav_rail.dart';
import '../../../ai/track_ai_bundle.dart';
import '../../../data/backup/trace_backup_codec.dart';
import '../../../data/hive/hive_service.dart';
import '../../../data/trace/trace_app_controller.dart';
import '../application/trace_template_store_controller.dart';
import '../../../features/settings/presentation/accent_color_screen.dart';
import '../../../features/settings/presentation/ai_settings_screen.dart';
import '../../../features/settings/presentation/bulk_reimport_screen.dart';
import '../../../features/settings/presentation/category_manager_screen.dart';
import '../../../features/settings/presentation/json_import_screen.dart';
import '../../../features/settings/presentation/raw_template_json_editor_screen.dart';
import '../../../features/settings/presentation/sms_audit_log_screen.dart';
import '../../onboarding/application/user_profile_controller.dart';
import '../../onboarding/domain/user_profile.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  static const routePath = '/settings';

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String? _busyAction;
  String? _busyMessage;

  bool _isBusy(String action) => _busyAction == action;

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileControllerProvider);
    final palette = Theme.of(context).colorScheme;
    final appState = ref.watch(traceAppControllerProvider);
    final templateStore = ref.watch(traceTemplateStoreProvider);
    final parseMode = ref.watch(trackParseModeProvider);
    final templateCount = appState.templates.length;
    final smsCount = appState.rawSms.length;

    return Scaffold(
      backgroundColor: TraceColors.background,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            ListView(
              padding: const EdgeInsets.only(right: 56),
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: TraceColors.border),
                    ),
                  ),
                  child: Row(
                    children: [
                      const _BackBox(),
                      const SizedBox(width: 12),
                      Container(width: 8, height: 8, color: palette.primary),
                      const SizedBox(width: 10),
                      Text(
                        'SETTINGS',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: TraceColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                _SectionHeader(label: 'PROFILE'),
                _SettingsRow(
                  icon: Icons.person_outline,
                  iconColor: palette.primary,
                  label: 'Display Name',
                  value: profile.displayName,
                  busy: _isBusy('display_name'),
                  onTap: () =>
                      _editDisplayName(context, ref, profile.displayName),
                ),
                _SettingsRow(
                  icon: Icons.category_outlined,
                  iconColor: palette.primary,
                  label: 'Category Manager',
                  value: '${appState.categories.length} categories',
                  onTap: () => context.push(CategoryManagerScreen.routePath),
                ),
                _SectionHeader(label: 'PERSONALIZATION'),
                _SettingsRow(
                  icon: Icons.palette_outlined,
                  iconColor: palette.primary,
                  label: 'Accent Color',
                  value: profile.accentColor.name,
                  onTap: () => context.push(AccentColorScreen.routePath),
                ),
                _SectionHeader(label: 'DATA MAINTENANCE'),
                _SettingsRow(
                  icon: Icons.refresh_outlined,
                  iconColor: palette.primary,
                  label: 'Refresh Parsing',
                  busy: _isBusy('refresh_parsing'),
                  onTap: () {
                    _runBusyAction(
                      action: 'refresh_parsing',
                      message: 'Refreshing parsed transactions',
                      work: () async {
                        ref
                            .read(traceAppControllerProvider.notifier)
                            .rerunAllSms();
                        showTraceFeedback(
                          context,
                          message:
                              'Reprocessed all stored SMS with current templates',
                          kind: TraceFeedbackKind.success,
                        );
                      },
                    );
                  },
                ),
                _SettingsRow(
                  icon: Icons.settings_backup_restore,
                  iconColor: palette.primary,
                  label: 'Reset Templates',
                  value: templateStore.sourceLabel,
                  busy: _isBusy('refresh_templates'),
                  onTap: () async {
                    await _runBusyAction(
                      action: 'refresh_templates',
                      message: 'Restoring bundled templates',
                      work: () async {
                        await ref
                            .read(traceTemplateStoreProvider.notifier)
                            .resetToBundled();
                        if (!context.mounted) return;
                        showTraceFeedback(
                          context,
                          message: 'Bundled templates restored',
                          kind: TraceFeedbackKind.success,
                        );
                      },
                    );
                  },
                ),
                _SettingsRow(
                  icon: Icons.upload_outlined,
                  iconColor: palette.primary,
                  label: 'Export Data',
                  busy: _isBusy('export_data'),
                  onTap: () => _exportData(context, ref),
                ),
                _SettingsRow(
                  icon: Icons.download_outlined,
                  iconColor: palette.primary,
                  label: 'Import Data',
                  busy: _isBusy('import_data'),
                  onTap: () => _importData(context, ref),
                ),
                _SettingsRow(
                  icon: Icons.refresh_outlined,
                  iconColor: palette.primary,
                  label: 'Bulk Re-Import',
                  onTap: () => context.push(BulkReimportScreen.routePath),
                ),
                _SettingsRow(
                  icon: Icons.delete_outline,
                  iconColor: TraceColors.error,
                  label: 'Clear All Data',
                  busy: _isBusy('clear_all'),
                  onTap: () => _confirmClearAll(context, ref),
                ),
                _SectionHeader(label: 'ADVANCED'),
                _SettingsRow(
                  icon: Icons.psychology_alt_outlined,
                  iconColor: palette.primary,
                  label: 'Parsing Mode',
                  value: parseMode.label,
                  onTap: () => context.push(AiSettingsScreen.routePath),
                ),
                _SettingsRow(
                  icon: Icons.data_object_outlined,
                  iconColor: palette.primary,
                  label: 'Import AI JSON',
                  onTap: () => context.push(JsonImportScreen.routePath),
                ),
                _SettingsRow(
                  icon: Icons.receipt_long_outlined,
                  iconColor: palette.primary,
                  label: 'SMS Audit Log',
                  value: '$smsCount records',
                  onTap: () => context.push(SmsAuditLogScreen.routePath),
                ),
                _SettingsRow(
                  icon: Icons.code_outlined,
                  iconColor: palette.primary,
                  label: 'Parser Labs',
                  value: '$templateCount templates',
                  onTap: () =>
                      context.push(RawTemplateJsonEditorScreen.routePath),
                ),
                _SettingsRow(
                  icon: Icons.info_outline,
                  iconColor: palette.primary,
                  label: 'About Track',
                  value: 'v1.0.0',
                  onTap: () => showTraceFeedback(
                    context,
                    message:
                        'Track has no internet permission. No cloud. No accounts. No ads.',
                    kind: TraceFeedbackKind.info,
                  ),
                ),
              ],
            ),
            Positioned(
              right: 0,
              top: MediaQuery.of(context).size.height * 0.38,
              child: TraceNavRail(
                current: TraceDestination.settings,
                accent: palette.primary,
              ),
            ),
            TraceLoadingOverlay(
              visible: _busyAction != null,
              label: _busyMessage ?? 'Working on settings',
              detail: 'Please wait while Track finishes this action.',
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editDisplayName(
    BuildContext context,
    WidgetRef ref,
    String current,
  ) async {
    final controller = TextEditingController(text: current);
    final updated = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: TraceColors.surface,
        title: const Text(
          'Display Name',
          style: TextStyle(
            fontFamily: TraceFonts.spaceGrotesk,
            color: TraceColors.textPrimary,
          ),
        ),
        content: TextField(
          controller: controller,
          style: const TextStyle(
            fontFamily: TraceFonts.spaceGrotesk,
            color: TraceColors.textPrimary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (updated != null && updated.isNotEmpty) {
      await _runBusyAction(
        action: 'display_name',
        message: 'Saving display name',
        work: () async {
          await ref
              .read(userProfileControllerProvider.notifier)
              .updateDisplayName(updated);
        },
      );
    }
  }

  Future<void> _exportData(BuildContext context, WidgetRef ref) async {
    await _runBusyAction(
      action: 'export_data',
      message: 'Preparing backup export',
      work: () async {
        final payload = encodeTraceBackup(
          profile: ref.read(userProfileControllerProvider),
          data: ref.read(traceAppControllerProvider),
        );
        await Clipboard.setData(ClipboardData(text: payload));
        if (!context.mounted) return;

        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: TraceColors.surface,
            title: const Text(
              'Backup Exported',
              style: TextStyle(
                fontFamily: TraceFonts.spaceGrotesk,
                color: TraceColors.textPrimary,
              ),
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: SelectableText(
                  payload,
                  style: monoStyle(
                    size: 11,
                    color: TraceColors.textMuted,
                    height: 1.4,
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
        );
        if (context.mounted) {
          showTraceFeedback(
            context,
            message: 'Backup copied to clipboard',
            kind: TraceFeedbackKind.success,
          );
        }
      },
    );
  }

  Future<void> _importData(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    var mode = 'merge';

    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return AlertDialog(
            backgroundColor: TraceColors.surface,
            title: const Text(
              'Import Backup',
              style: TextStyle(
                fontFamily: TraceFonts.spaceGrotesk,
                color: TraceColors.textPrimary,
              ),
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: controller,
                    maxLines: 12,
                    style: monoStyle(
                      size: 11,
                      color: TraceColors.textPrimary,
                      height: 1.4,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Paste backup JSON',
                    ),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'merge', label: Text('Merge')),
                      ButtonSegment(value: 'replace', label: Text('Replace')),
                    ],
                    selected: {mode},
                    onSelectionChanged: (values) {
                      setModalState(() => mode = values.first);
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Import'),
              ),
            ],
          );
        },
      ),
    );

    if (accepted != true) return;

    try {
      await _runBusyAction(
        action: 'import_data',
        message: 'Importing backup',
        work: () async {
          final payload = decodeTraceBackup(controller.text.trim());
          if (mode == 'replace') {
            ref
                .read(traceAppControllerProvider.notifier)
                .replaceState(payload.data);
            await ref
                .read(userProfileControllerProvider.notifier)
                .saveProfile(payload.profile);
          } else {
            ref
                .read(traceAppControllerProvider.notifier)
                .mergeState(payload.data);
            final current = ref.read(userProfileControllerProvider);
            await ref
                .read(userProfileControllerProvider.notifier)
                .saveProfile(
                  current.copyWith(
                    displayName: payload.profile.displayName.isEmpty
                        ? current.displayName
                        : payload.profile.displayName,
                    accentColor: payload.profile.accentColor,
                  ),
                );
          }
          if (context.mounted) {
            showTraceFeedback(
              context,
              message: 'Backup imported',
              kind: TraceFeedbackKind.success,
            );
          }
        },
      );
    } on FormatException catch (error) {
      if (context.mounted) {
        showTraceFeedback(
          context,
          message: error.message,
          kind: TraceFeedbackKind.error,
        );
      }
    }
  }

  Future<void> _confirmClearAll(BuildContext context, WidgetRef ref) async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: TraceColors.surface,
        title: const Text(
          'Clear All Data?',
          style: TextStyle(
            fontFamily: TraceFonts.spaceGrotesk,
            color: TraceColors.textPrimary,
          ),
        ),
        content: const Text(
          'All local Track data will be removed, including transactions, templates, parser overrides, audit history, and profile setup.',
          style: TextStyle(
            fontFamily: TraceFonts.spaceGrotesk,
            color: TraceColors.textMuted,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: TraceColors.error),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (shouldClear == true) {
      await _runBusyAction(
        action: 'clear_all',
        message: 'Clearing all Track data',
        work: () async {
          await HiveService.instance.clearAllBoxes();
          await ref
              .read(userProfileControllerProvider.notifier)
              .saveProfile(UserProfile.initial());
          ref.read(traceAppControllerProvider.notifier).clearAllData();
          await deleteAiBundles();
          ref.invalidate(trackParseModeProvider);
          await ref.read(traceTemplateStoreProvider.notifier).resetToBundled();
          if (context.mounted) {
            showTraceFeedback(
              context,
              message: 'All captured data cleared',
              kind: TraceFeedbackKind.success,
            );
          }
        },
      );
    }
  }

  Future<void> _runBusyAction({
    required String action,
    required String message,
    required Future<void> Function() work,
  }) async {
    if (_busyAction != null) return;
    setState(() {
      _busyAction = action;
      _busyMessage = message;
    });
    try {
      await work();
    } finally {
      if (mounted) {
        setState(() {
          _busyAction = null;
          _busyMessage = null;
        });
      }
    }
  }
}

class _BackBox extends StatelessWidget {
  const _BackBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(border: Border.all(color: TraceColors.border)),
      child: IconButton(
        onPressed: () => Navigator.of(context).pop(),
        icon: const Icon(Icons.chevron_left, color: TraceColors.textMuted),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: TraceColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: TraceColors.textMuted),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    this.value,
    this.busy = false,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String? value;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: busy ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: TraceColors.border)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontFamily: TraceFonts.spaceGrotesk,
                  color: TraceColors.textPrimary,
                ),
              ),
            ),
            if (value != null) ...[
              Flexible(
                child: Text(
                  value!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: monoStyle(size: 11, color: TraceColors.textMuted),
                ),
              ),
              const SizedBox(width: 8),
            ],
            busy
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.chevron_right, color: TraceColors.textMuted),
          ],
        ),
      ),
    );
  }
}
