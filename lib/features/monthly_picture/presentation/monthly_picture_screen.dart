import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../ai/track_parse_mode.dart';
import '../../../app/theme/trace_theme.dart';
import '../../../core/feedback/trace_feedback.dart';
import '../../../core/formatting/inr_formatter.dart';
import '../../../core/widgets/trace_loading.dart';
import '../../../core/widgets/trace_nav_rail.dart';
import '../../../kotlin_bridge/android_sms_bridge.dart';
import '../../../data/trace/trace_insights.dart';
import '../../correction_queue/presentation/correction_queue_screen.dart';
import '../../home/application/selected_month_provider.dart';
import '../../home/application/trace_query_providers.dart';
import '../../ledger/presentation/ledger_screen.dart';
import '../../onboarding/application/permission_health_provider.dart';
import '../../onboarding/application/user_profile_controller.dart';
import 'ai_transaction_import_screen.dart';

class MonthlyPictureScreen extends ConsumerStatefulWidget {
  const MonthlyPictureScreen({super.key});

  static const routePath = '/home';

  @override
  ConsumerState<MonthlyPictureScreen> createState() =>
      _MonthlyPictureScreenState();
}

class _MonthlyPictureScreenState extends ConsumerState<MonthlyPictureScreen> {
  bool _busy = false;
  String _busyLabel = '';
  String? _busyDetail;

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileControllerProvider);
    final parseMode = ref.watch(trackParseModeProvider);
    final permissionHealth = ref.watch(smsPermissionHealthProvider);
    final selectedMonth = ref.watch(selectedMonthProvider);
    final summaryAsync = ref.watch(monthlySummaryProvider);
    final palette = Theme.of(context).colorScheme;
    final currentMonth = DateTime(DateTime.now().year, DateTime.now().month);
    final isViewingCurrentMonth =
        selectedMonth.year == currentMonth.year &&
        selectedMonth.month == currentMonth.month;
    final isAiImportMode = parseMode == TrackParseMode.autoAi;
    final notificationDeprived =
        !isAiImportMode &&
        (permissionHealth.value == false || !profile.smsPermissionGranted);
    final summary = summaryAsync.valueOrNull;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 56, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              onPressed: () => _changeMonth(-1),
                              icon: const Icon(
                                Icons.chevron_left,
                                color: TraceColors.textMuted,
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: _openMonthPicker,
                                child: Text(
                                  _monthLabel(selectedMonth),
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(
                                        color: TraceColors.textPrimary,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 22,
                                        letterSpacing: 0.8,
                                      ),
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: isViewingCurrentMonth
                                  ? null
                                  : () => _changeMonth(1),
                              icon: const Icon(
                                Icons.chevron_right,
                                color: TraceColors.textMuted,
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                border: Border.all(color: palette.primary),
                                color: palette.primaryContainer,
                              ),
                              child: IconButton(
                                onPressed: () => context.push(
                                  AiTransactionImportScreen.routePath,
                                ),
                                icon: Icon(
                                  Icons.add,
                                  size: 20,
                                  color: palette.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              decoration: BoxDecoration(
                                border: Border.all(color: TraceColors.border),
                              ),
                              child: IconButton(
                                onPressed: _openMonthPicker,
                                icon: const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 18,
                                  color: TraceColors.textMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (notificationDeprived) ...[
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: palette.primary,
                                width: 2,
                              ),
                              color: palette.primaryContainer,
                            ),
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.warning_amber_rounded,
                                  color: palette.primary,
                                  size: 18,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Passive tracking is disabled. Grant SMS access to resume automatic capture and re-import missed history.',
                                    style: _monthlyBodyMuted.copyWith(
                                      color: TraceColors.textPrimary,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              OutlinedButton.icon(
                                onPressed: _busy ? null : _recoverSmsAccess,
                                icon:
                                    _busy &&
                                        _busyLabel == 'Restoring SMS access'
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.lock_open_outlined),
                                label: Text(
                                  _busy && _busyLabel == 'Restoring SMS access'
                                      ? 'Granting...'
                                      : 'Grant Access',
                                ),
                              ),
                              FilledButton.icon(
                                onPressed: _busy
                                    ? null
                                    : _reimportMissedHistory,
                                icon:
                                    _busy &&
                                        _busyLabel ==
                                            'Starting 6-month re-import'
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                TraceColors.background,
                                              ),
                                        ),
                                      )
                                    : const Icon(Icons.history_toggle_off),
                                label: Text(
                                  _busy &&
                                          _busyLabel ==
                                              'Starting 6-month re-import'
                                      ? 'Starting...'
                                      : 'Re-Import 6M',
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 20),
                        GestureDetector(
                          onTap: () =>
                              context.go(CorrectionQueueScreen.routePath),
                          child: _CorrectionBadge(
                            count: summary?.correctionCount ?? 0,
                            color: palette.primary,
                          ),
                        ),
                        const SizedBox(height: 18),
                        if (summaryAsync.isLoading && summary == null) ...[
                          const TraceInlineLoader(
                            label: 'Loading monthly picture...',
                            detail:
                                'Crunching this month’s totals and category breakdowns.',
                          ),
                        ] else if (summaryAsync.hasError &&
                            summary == null) ...[
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              border: Border.all(color: TraceColors.error),
                              color: TraceColors.surface,
                            ),
                            padding: const EdgeInsets.all(18),
                            child: const Text(
                              'Could not load monthly picture.',
                              style: TextStyle(
                                fontFamily: TraceFonts.spaceGrotesk,
                                color: TraceColors.textMuted,
                              ),
                            ),
                          ),
                        ] else if (!(summary?.hasData ?? false)) ...[
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              border: Border.all(color: TraceColors.border),
                              color: TraceColors.surface,
                            ),
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('NO DATA YET', style: _heroLabelStyle),
                                const SizedBox(height: 10),
                                Text(
                                  isAiImportMode
                                      ? 'Import parsed AI JSON to start building your monthly picture.'
                                      : 'Import SMS history to see your monthly picture here.',
                                  style: const TextStyle(
                                    fontFamily: TraceFonts.spaceGrotesk,
                                    color: TraceColors.textMuted,
                                    height: 1.5,
                                  ),
                                ),
                                if (isAiImportMode) ...[
                                  const SizedBox(height: 16),
                                  FilledButton.icon(
                                    onPressed: () => context.push(
                                      AiTransactionImportScreen.routePath,
                                    ),
                                    icon: const Icon(
                                      Icons.data_object_outlined,
                                    ),
                                    label: const Text('Add Transactions'),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ] else ...[
                          Text('TOTAL SPENT', style: _heroLabelStyle),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '₹',
                                style: monoStyle(
                                  size: 40,
                                  weight: FontWeight.w700,
                                  color: palette.primary,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  formatInrWithoutSymbol(summary!.spent),
                                  style: monoStyle(
                                    size: 56,
                                    weight: FontWeight.w700,
                                    color: palette.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: palette.primary,
                                width: 2,
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  summary.comparisonFraction >= 0
                                      ? Icons.trending_up
                                      : Icons.trending_down,
                                  color: palette.secondary,
                                  size: 15,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${summary.comparisonFraction >= 0 ? '+' : ''}${(summary.comparisonFraction * 100).toStringAsFixed(1)}%',
                                  style: monoStyle(
                                    size: 14,
                                    color: palette.secondary,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'At this rate, ${formatInr(summary.projectedSpend)} by month-end',
                            style: _monthlyBodyMuted.copyWith(
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text('RECEIVED', style: _sectionStyle),
                          const SizedBox(height: 4),
                          Text(
                            formatInr(summary.received),
                            style: monoStyle(
                              size: 16,
                              color: TraceColors.textPrimary,
                              weight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 28),
                          Text('WHERE IT WENT', style: _heroLabelStyle),
                          const SizedBox(height: 12),
                          ...summary.categories.map(
                            (category) => GestureDetector(
                              onTap: () => context.go(
                                '${LedgerScreen.routePath}?category=${Uri.encodeComponent(category.name)}&month=${selectedMonth.year.toString().padLeft(4, '0')}-${selectedMonth.month.toString().padLeft(2, '0')}',
                              ),
                              child: _CategoryRow(
                                category: category,
                                accent: palette.primary,
                                isLast: identical(
                                  category,
                                  summary.categories.last,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 32),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              right: 0,
              top: MediaQuery.of(context).size.height * 0.36,
              child: TraceNavRail(
                current: TraceDestination.monthly,
                accent: palette.primary,
              ),
            ),
            TraceLoadingOverlay(
              visible: _busy,
              label: _busyLabel,
              detail: _busyDetail,
            ),
          ],
        ),
      ),
    );
  }

  void _changeMonth(int delta) {
    final current = ref.read(selectedMonthProvider);
    final candidate = DateTime(current.year, current.month + delta);
    final currentMonth = DateTime(DateTime.now().year, DateTime.now().month);
    ref
        .read(selectedMonthProvider.notifier)
        .setMonth(candidate.isAfter(currentMonth) ? currentMonth : candidate);
  }

  void _openMonthPicker() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: TraceColors.surface,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Select Month', style: _monthPickerTitleStyle),
              const SizedBox(height: 16),
              for (final month in List<DateTime>.generate(12, (index) {
                final now = DateTime.now();
                return DateTime(now.year, now.month - index);
              }))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(_monthLabel(month), style: _monthlyBodyPrimary),
                  trailing:
                      month.year == ref.read(selectedMonthProvider).year &&
                          month.month == ref.read(selectedMonthProvider).month
                      ? const Icon(Icons.check, color: TraceColors.textPrimary)
                      : null,
                  onTap: () {
                    ref.read(selectedMonthProvider.notifier).setMonth(month);
                    Navigator.of(context).pop();
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _recoverSmsAccess() async {
    await _runBusyAction(
      label: 'Restoring SMS access',
      detail: 'Checking permissions and updating Track.',
      action: () async {
        final status = await Permission.sms.status;
        final granted = await _requestSmsPermission(status);
        await ref
            .read(userProfileControllerProvider.notifier)
            .updateSmsPermissionGranted(granted);
        ref.invalidate(smsPermissionHealthProvider);
        if (!mounted) return;

        showTraceFeedback(
          context,
          message: granted
              ? 'SMS access restored. You can re-import missed history now.'
              : 'SMS access is still disabled.',
          kind: granted ? TraceFeedbackKind.success : TraceFeedbackKind.error,
        );
      },
    );
  }

  Future<void> _reimportMissedHistory() async {
    await _runBusyAction(
      label: 'Starting 6-month re-import',
      detail: 'Reconnecting SMS access and queuing a background import.',
      action: () async {
        final status = await Permission.sms.status;
        final granted = await _requestSmsPermission(
          status,
          allowSettings: false,
        );
        if (!granted) {
          if (!mounted) return;
          showTraceFeedback(
            context,
            message: 'Grant SMS access first, then re-import missed history.',
            kind: TraceFeedbackKind.error,
          );
          return;
        }

        await ref
            .read(userProfileControllerProvider.notifier)
            .updateSmsPermissionGranted(true);
        ref.invalidate(smsPermissionHealthProvider);
        await AndroidSmsBridge.requestBulkImport(months: 6);
        if (!mounted) return;
        showTraceFeedback(
          context,
          message: '6-month re-import started in the background.',
          kind: TraceFeedbackKind.info,
        );
      },
    );
  }

  Future<void> _runBusyAction({
    required String label,
    String? detail,
    required Future<void> Function() action,
  }) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _busyLabel = label;
      _busyDetail = detail;
    });
    try {
      await action();
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _busyLabel = '';
          _busyDetail = null;
        });
      }
    }
  }

  Future<bool> _requestSmsPermission(
    PermissionStatus status, {
    bool allowSettings = true,
  }) async {
    var current = status;
    if (!current.isGranted &&
        !current.isLimited &&
        !current.isProvisional &&
        !current.isPermanentlyDenied) {
      current = await Permission.sms.request();
    }

    if (current.isGranted || current.isLimited || current.isProvisional) {
      return true;
    }

    if (!allowSettings) {
      return false;
    }

    await openAppSettings();
    final refreshed = await Permission.sms.status;
    return refreshed.isGranted ||
        refreshed.isLimited ||
        refreshed.isProvisional;
  }
}

class _CorrectionBadge extends StatelessWidget {
  const _CorrectionBadge({required this.count, required this.color});

  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(border: Border.all(color: color, width: 2)),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.warning_amber_rounded, size: 14, color: color),
          const SizedBox(width: 8),
          Text(
            '$count CORRECTIONS',
            style: monoStyle(size: 12, color: color, weight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.accent,
    required this.isLast,
  });

  final TraceCategoryTotal category;
  final Color accent;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: TraceColors.border)),
      ),
      child: Row(
        children: [
          Expanded(child: Text(category.name, style: _monthlyBodyPrimary)),
          const SizedBox(width: 16),
          SizedBox(
            width: 96,
            height: 14,
            child: Stack(
              children: [
                Positioned.fill(child: Container(color: TraceColors.surface)),
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: category.fill,
                  child: Container(
                    color: accent.withValues(alpha: category.fill),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 78,
            child: Text(
              formatInr(category.amount),
              textAlign: TextAlign.right,
              style: monoStyle(size: 14, color: TraceColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

String _monthLabel(DateTime month) {
  const names = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return '${names[month.month - 1]} ${month.year}';
}

final _heroLabelStyle = TextStyle(
  fontFamily: TraceFonts.spaceGrotesk,
  fontSize: 11,
  fontWeight: FontWeight.w700,
  color: TraceColors.textMuted,
  letterSpacing: 1.2,
);

final _sectionStyle = TextStyle(
  fontFamily: TraceFonts.spaceGrotesk,
  fontSize: 10,
  fontWeight: FontWeight.w700,
  color: TraceColors.textMuted,
  letterSpacing: 1.2,
);

final _monthlyBodyMuted = TextStyle(
  fontFamily: TraceFonts.spaceGrotesk,
  fontSize: 14,
  color: TraceColors.textMuted,
);

final _monthlyBodyPrimary = TextStyle(
  fontFamily: TraceFonts.spaceGrotesk,
  fontSize: 14,
  fontWeight: FontWeight.w500,
  color: TraceColors.textPrimary,
);

final _monthPickerTitleStyle = TextStyle(
  fontFamily: TraceFonts.spaceGrotesk,
  fontSize: 20,
  fontWeight: FontWeight.w700,
  color: TraceColors.textPrimary,
);
