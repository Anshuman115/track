import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/trace_theme.dart';
import '../../../core/feedback/trace_feedback.dart';
import '../../../kotlin_bridge/android_sms_bridge.dart';
import '../../../kotlin_bridge/import_progress_controller.dart';
import 'components/settings_top_bar.dart';

class BulkReimportScreen extends ConsumerStatefulWidget {
  const BulkReimportScreen({super.key});

  static const routePath = '/settings/reimport';

  @override
  ConsumerState<BulkReimportScreen> createState() => _BulkReimportScreenState();
}

class _BulkReimportScreenState extends ConsumerState<BulkReimportScreen> {
  String _selectedRange = '6 Months';

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).colorScheme;
    final progress = ref.watch(traceImportProgressProvider);
    final institutions = progress.institutions.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      backgroundColor: TraceColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const SettingsTopBar(title: 'BULK RE-IMPORT'),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: progress.inProgress || progress.done
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            progress.done
                                ? 'Re-Import Complete'
                                : 'Re-Importing',
                            style: const TextStyle(
                              fontFamily: TraceFonts.spaceGrotesk,
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: TraceColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            progress.done
                                ? 'Messages Track had not seen before were added.'
                                : 'Scanning SMS and updating transaction records...',
                            style: const TextStyle(
                              fontFamily: TraceFonts.spaceGrotesk,
                              color: TraceColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Container(
                            height: 12,
                            decoration: BoxDecoration(
                              border: Border.all(color: TraceColors.border),
                            ),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: progress.total == 0
                                  ? 0
                                  : progress.processed / progress.total,
                              child: Container(color: palette.primary),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text(
                                '${progress.processed} / ${progress.total == 0 ? '?' : progress.total} SMS',
                                style: monoStyle(
                                  size: 12,
                                  color: palette.secondary,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                progress.done ? 'Done' : _selectedRange,
                                style: monoStyle(
                                  size: 12,
                                  color: TraceColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border.all(color: TraceColors.border),
                              ),
                              child: ListView(
                                children: institutions.isEmpty
                                    ? [
                                        const Padding(
                                          padding: EdgeInsets.all(16),
                                          child: Text(
                                            'Waiting for importer batches...',
                                            style: TextStyle(
                                              fontFamily:
                                                  TraceFonts.spaceGrotesk,
                                              color: TraceColors.textMuted,
                                            ),
                                          ),
                                        ),
                                      ]
                                    : institutions
                                          .map(
                                            (inst) => Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 16,
                                                    vertical: 14,
                                                  ),
                                              decoration: const BoxDecoration(
                                                border: Border(
                                                  bottom: BorderSide(
                                                    color: TraceColors.border,
                                                  ),
                                                ),
                                              ),
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    progress.done
                                                        ? Icons.check
                                                        : Icons.crop_square,
                                                    size: 15,
                                                    color: palette.primary,
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: Text(
                                                      inst.key,
                                                      style: const TextStyle(
                                                        fontFamily: TraceFonts
                                                            .spaceGrotesk,
                                                        color: TraceColors
                                                            .textPrimary,
                                                      ),
                                                    ),
                                                  ),
                                                  Text(
                                                    '${inst.value} sms',
                                                    style: monoStyle(
                                                      size: 12,
                                                      color: progress.done
                                                          ? palette.secondary
                                                          : TraceColors
                                                                .textMuted,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          )
                                          .toList(),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (progress.done)
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                onPressed: () {
                                  ref
                                      .read(
                                        traceImportProgressProvider.notifier,
                                      )
                                      .reset();
                                  Navigator.of(context).pop();
                                },
                                child: const Text('Back to Settings'),
                              ),
                            ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Select Range',
                            style: TextStyle(
                              fontFamily: TraceFonts.spaceGrotesk,
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: TraceColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Scan the SMS inbox again for the selected period. Messages Track already knows are skipped.',
                            style: TextStyle(
                              fontFamily: TraceFonts.spaceGrotesk,
                              color: TraceColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 24),
                          for (final range in const [
                            '1 Month',
                            '3 Months',
                            '6 Months',
                            '12 Months',
                            'All Time',
                          ])
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: InkWell(
                                onTap: () =>
                                    setState(() => _selectedRange = range),
                                child: Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: _selectedRange == range
                                          ? palette.primary
                                          : TraceColors.border,
                                      width: 2,
                                    ),
                                    color: _selectedRange == range
                                        ? palette.primaryContainer
                                        : Colors.transparent,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 16,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          range,
                                          style: const TextStyle(
                                            fontFamily: TraceFonts.spaceGrotesk,
                                            color: TraceColors.textPrimary,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                      if (_selectedRange == range)
                                        Icon(
                                          Icons.check,
                                          color: palette.primary,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          const Spacer(),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: _startImport,
                              child: const Text('Start Re-Import'),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _startImport() async {
    ref.read(traceImportProgressProvider.notifier).start();
    final started = await AndroidSmsBridge.requestBulkImport(
      months: _rangeToMonths(_selectedRange),
    );
    if (!started) {
      ref.read(traceImportProgressProvider.notifier).reset();
      if (!mounted) return;
      showTraceFeedback(
        context,
        message: 'Grant SMS access from the home screen first',
        kind: TraceFeedbackKind.error,
      );
      return;
    }
    if (mounted) {
      showTraceFeedback(
        context,
        message: 'Bulk re-import started',
        kind: TraceFeedbackKind.info,
      );
    }
  }
}

int? _rangeToMonths(String label) {
  switch (label) {
    case '1 Month':
      return 1;
    case '3 Months':
      return 3;
    case '6 Months':
      return 6;
    case '12 Months':
      return 12;
    case 'All Time':
      return null;
  }
  return null;
}
