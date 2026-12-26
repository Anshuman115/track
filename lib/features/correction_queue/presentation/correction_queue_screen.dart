import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/trace_theme.dart';
import '../../../core/feedback/trace_feedback.dart';
import '../../../core/formatting/inr_formatter.dart';
import '../../../core/widgets/trace_nav_rail.dart';
import '../../../data/trace/trace_app_controller.dart';
import '../../../data/trace/trace_models.dart';
import '../../transaction_detail/presentation/transaction_detail_screen.dart';

class CorrectionQueueScreen extends ConsumerWidget {
  const CorrectionQueueScreen({super.key});

  static const routePath = '/corrections';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(traceAppControllerProvider);
    final palette = Theme.of(context).colorScheme;
    final controller = ref.read(traceAppControllerProvider.notifier);

    final grouped = <CorrectionType, List<TraceCorrection>>{};
    for (final correction in appState.corrections) {
      grouped.putIfAbsent(correction.type, () => []).add(correction);
    }

    return Scaffold(
      backgroundColor: TraceColors.background,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Column(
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
                      Container(width: 8, height: 8, color: palette.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'CORRECTIONS',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: TraceColors.textPrimary),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: palette.primary, width: 2),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        child: Row(
                          children: [
                            Text(
                              '${appState.corrections.length}',
                              style: monoStyle(
                                size: 12,
                                color: palette.primary,
                                weight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'OPEN',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: palette.secondary,
                                    fontSize: 10,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: appState.corrections.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: palette.primary,
                                    width: 2,
                                  ),
                                  color: palette.primaryContainer,
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  Icons.check,
                                  color: palette.primary,
                                ),
                              ),
                              const SizedBox(height: 20),
                              const Text(
                                'QUEUE CLEAR',
                                style: TextStyle(
                                  fontFamily: TraceFonts.spaceGrotesk,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: TraceColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 48),
                                child: Text(
                                  'All flagged items have been resolved. Your ledger is clean and consistent.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: TraceFonts.spaceGrotesk,
                                    color: TraceColors.textMuted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.only(right: 56),
                          children: grouped.entries
                              .map(
                                (entry) => Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: double.infinity,
                                      color: TraceColors.surface,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 10,
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              _header(entry.key),
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelSmall
                                                  ?.copyWith(
                                                    color:
                                                        TraceColors.textMuted,
                                                  ),
                                            ),
                                          ),
                                          Text(
                                            '${entry.value.length} items',
                                            style: monoStyle(
                                              size: 11,
                                              color: TraceColors.textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    ...entry.value.map((correction) {
                                      final transaction = appState.transactions
                                          .where(
                                            (item) =>
                                                item.id ==
                                                correction.transactionId,
                                          )
                                          .first;
                                      final relatedSms = appState.rawSms
                                          .where(
                                            (sms) =>
                                                sms.linkedTransactionId ==
                                                transaction.id,
                                          )
                                          .firstOrNull;
                                      final relatedCorrections = appState
                                          .corrections
                                          .where(
                                            (entry) =>
                                                entry.transactionId ==
                                                transaction.id,
                                          )
                                          .toList();
                                      return Dismissible(
                                        key: ValueKey(correction.id),
                                        background: Container(
                                          color: TraceColors.error,
                                        ),
                                        onDismissed: (_) {
                                          controller.dismissCorrection(
                                            correction.id,
                                          );
                                          showTraceFeedback(
                                            context,
                                            message: 'Correction dismissed',
                                            kind: TraceFeedbackKind.undo,
                                            actionLabel: 'UNDO',
                                            onAction: () => controller
                                                .restoreCorrection(correction),
                                          );
                                        },
                                        child: InkWell(
                                          onTap: () {
                                            switch (correction.type) {
                                              case CorrectionType.uncategorized:
                                                _pickCategory(
                                                  context,
                                                  ref,
                                                  transaction.id,
                                                );
                                                break;
                                              case CorrectionType.selfTransfer:
                                                _confirmSelfTransfer(
                                                  context,
                                                  controller,
                                                  transaction,
                                                );
                                                break;
                                              case CorrectionType.duplicate:
                                                _openDuplicateView(
                                                  context,
                                                  ref,
                                                  transaction,
                                                  relatedSms,
                                                  relatedCorrections,
                                                );
                                                break;
                                              case CorrectionType.anomaly:
                                                context.push(
                                                  '${TransactionDetailScreen.routeBase}/${transaction.id}',
                                                );
                                                break;
                                            }
                                          },
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 3,
                                                height: 88,
                                                color: palette.primary
                                                    .withValues(
                                                      alpha: correction.opacity,
                                                    ),
                                              ),
                                              Expanded(
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 16,
                                                        vertical: 14,
                                                      ),
                                                  decoration:
                                                      const BoxDecoration(
                                                        border: Border(
                                                          bottom: BorderSide(
                                                            color: TraceColors
                                                                .border,
                                                          ),
                                                        ),
                                                      ),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          Expanded(
                                                            child: Text(
                                                              correction.label,
                                                              style: Theme.of(context)
                                                                  .textTheme
                                                                  .labelSmall
                                                                  ?.copyWith(
                                                                    color: palette
                                                                        .primary
                                                                        .withValues(
                                                                          alpha:
                                                                              correction.opacity,
                                                                        ),
                                                                  ),
                                                            ),
                                                          ),
                                                          Text(
                                                            correction
                                                                .dateLabel,
                                                            style: monoStyle(
                                                              size: 11,
                                                              color: TraceColors
                                                                  .textMuted,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(height: 6),
                                                      Row(
                                                        children: [
                                                          Expanded(
                                                            child: Column(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              children: [
                                                                Text(
                                                                  transaction
                                                                      .merchant,
                                                                  style: const TextStyle(
                                                                    fontFamily:
                                                                        TraceFonts
                                                                            .spaceGrotesk,
                                                                    fontSize:
                                                                        15,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w500,
                                                                    color: TraceColors
                                                                        .textPrimary,
                                                                  ),
                                                                ),
                                                                const SizedBox(
                                                                  height: 2,
                                                                ),
                                                                Text(
                                                                  correction
                                                                      .detail,
                                                                  style: const TextStyle(
                                                                    fontFamily:
                                                                        TraceFonts
                                                                            .spaceGrotesk,
                                                                    fontSize:
                                                                        12,
                                                                    color: TraceColors
                                                                        .textMuted,
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            width: 12,
                                                          ),
                                                          Text(
                                                            formatInr(
                                                              transaction
                                                                  .amount,
                                                            ),
                                                            style: monoStyle(
                                                              size: 14,
                                                              color: TraceColors
                                                                  .textPrimary,
                                                              weight: FontWeight
                                                                  .w600,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }),
                                  ],
                                ),
                              )
                              .toList(),
                        ),
                ),
              ],
            ),
            Positioned(
              right: 0,
              top: MediaQuery.of(context).size.height * 0.38,
              child: TraceNavRail(
                current: TraceDestination.corrections,
                accent: palette.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _header(CorrectionType type) {
    switch (type) {
      case CorrectionType.anomaly:
        return 'ANOMALY - LARGE AMOUNT';
      case CorrectionType.uncategorized:
        return 'UNCATEGORIZED';
      case CorrectionType.duplicate:
        return 'DUPLICATE CANDIDATE';
      case CorrectionType.selfTransfer:
        return 'SELF-TRANSFER CANDIDATE';
    }
  }

  void _pickCategory(
    BuildContext context,
    WidgetRef ref,
    String transactionId,
  ) {
    final categories = ref.read(traceAppControllerProvider).categories;
    final controller = ref.read(traceAppControllerProvider.notifier);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: TraceColors.surface,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.72,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Choose Category',
                    style: TextStyle(
                      fontFamily: TraceFonts.spaceGrotesk,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: TraceColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final category in categories)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              category,
                              style: const TextStyle(
                                fontFamily: TraceFonts.spaceGrotesk,
                                color: TraceColors.textPrimary,
                              ),
                            ),
                            onTap: () {
                              controller.updateTransactionCategory(
                                transactionId,
                                category,
                              );
                              Navigator.of(context).pop();
                              showTraceFeedback(
                                context,
                                message: 'Category updated',
                                kind: TraceFeedbackKind.success,
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmSelfTransfer(
    BuildContext context,
    TraceAppController controller,
    TraceTransaction transaction,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: TraceColors.surface,
        title: const Text(
          'Mark as Self Transfer?',
          style: TextStyle(
            fontFamily: TraceFonts.spaceGrotesk,
            color: TraceColors.textPrimary,
          ),
        ),
        content: Text(
          '${transaction.merchant} will move to the Self Transfer category and be excluded from monthly spend totals.',
          style: const TextStyle(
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
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    controller.markSelfTransfer(transaction.id);
    showTraceFeedback(
      context,
      message: 'Marked as self-transfer',
      kind: TraceFeedbackKind.success,
    );
  }

  void _openDuplicateView(
    BuildContext context,
    WidgetRef ref,
    TraceTransaction transaction,
    TraceRawSms? relatedSms,
    List<TraceCorrection> relatedCorrections,
  ) {
    final appState = ref.read(traceAppControllerProvider);
    final controller = ref.read(traceAppControllerProvider.notifier);
    final candidate = appState.transactions
        .where(
          (entry) =>
              entry.id != transaction.id &&
              entry.amount == transaction.amount &&
              entry.direction == transaction.direction &&
              entry.dateTime.difference(transaction.dateTime).inMinutes.abs() <=
                  60,
        )
        .firstOrNull;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: TraceColors.surface,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Duplicate Candidate',
                style: TextStyle(
                  fontFamily: TraceFonts.spaceGrotesk,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: TraceColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              _DuplicateRow(label: 'Current', transaction: transaction),
              if (candidate != null) ...[
                const SizedBox(height: 8),
                _DuplicateRow(label: 'Near Match', transaction: candidate),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    controller.dismissCorrection(
                      'corr_duplicate_${transaction.id}',
                    );
                    Navigator.of(context).pop();
                    showTraceFeedback(
                      context,
                      message: 'Duplicate flag dismissed',
                      kind: TraceFeedbackKind.info,
                    );
                  },
                  child: const Text('Keep Both'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    controller.deleteTransaction(transaction.id);
                    Navigator.of(context).pop();
                    showTraceFeedback(
                      context,
                      message: 'Transaction deleted',
                      kind: TraceFeedbackKind.undo,
                      actionLabel: 'UNDO',
                      onAction: () => controller.restoreTransaction(
                        transaction,
                        sms: relatedSms,
                        corrections: relatedCorrections,
                      ),
                    );
                  },
                  child: const Text('Delete This One'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DuplicateRow extends StatelessWidget {
  const _DuplicateRow({required this.label, required this.transaction});

  final String label;
  final TraceTransaction transaction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(border: Border.all(color: TraceColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: TraceColors.textMuted),
          ),
          const SizedBox(height: 6),
          Text(
            transaction.merchant,
            style: const TextStyle(
              fontFamily: TraceFonts.spaceGrotesk,
              color: TraceColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${formatInr(transaction.amount)}  •  ${transaction.dateLabel}',
            style: monoStyle(size: 11, color: TraceColors.textMuted),
          ),
        ],
      ),
    );
  }
}

extension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
