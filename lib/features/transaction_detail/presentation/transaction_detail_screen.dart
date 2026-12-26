import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/trace_theme.dart';
import '../../../core/feedback/trace_feedback.dart';
import '../../../core/formatting/inr_formatter.dart';
import '../../../data/trace/trace_app_controller.dart';
import '../../../data/trace/trace_models.dart';

class TransactionDetailScreen extends ConsumerWidget {
  const TransactionDetailScreen({super.key, required this.transactionId});

  static const routeBase = '/transaction';

  final String transactionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(traceAppControllerProvider);
    final transaction = appState.transactions
        .where((entry) => entry.id == transactionId)
        .cast<TraceTransaction?>()
        .firstOrNull;

    if (transaction == null) {
      return Scaffold(
        backgroundColor: TraceColors.background,
        body: const SafeArea(
          child: Center(
            child: Text(
              'Transaction not found',
              style: TextStyle(
                fontFamily: TraceFonts.spaceGrotesk,
                color: TraceColors.textPrimary,
              ),
            ),
          ),
        ),
      );
    }

    final palette = Theme.of(context).colorScheme;
    final controller = ref.read(traceAppControllerProvider.notifier);
    final relatedSms = appState.rawSms
        .where((entry) => entry.linkedTransactionId == transaction.id)
        .firstOrNull;
    final relatedCorrections = appState.corrections
        .where((entry) => entry.transactionId == transaction.id)
        .toList();

    return Scaffold(
      backgroundColor: TraceColors.background,
      body: SafeArea(
        child: ListView(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: TraceColors.border)),
              ),
              child: Row(
                children: [
                  _BackButton(context),
                  const SizedBox(width: 12),
                  Container(width: 8, height: 8, color: palette.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'TRANSACTION',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: TraceColors.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    transaction.dateLabel,
                    style: monoStyle(size: 11, color: TraceColors.textMuted),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: TraceColors.border)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        transaction.direction == TraceDirection.debit
                            ? '↑'
                            : '↓',
                        style: monoStyle(
                          size: 14,
                          color: palette.primary,
                          weight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        transaction.direction == TraceDirection.debit
                            ? 'DEBIT'
                            : 'CREDIT',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: palette.secondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '₹',
                        style: monoStyle(
                          size: 36,
                          color: palette.primary,
                          weight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        formatInrWithoutSymbol(transaction.amount),
                        style: monoStyle(
                          size: 48,
                          color: palette.primary,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  if (transaction.personalShareAmount != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'MY PART ${formatInr(transaction.personalShareAmount!)}',
                      style: monoStyle(
                        size: 12,
                        color: palette.secondary,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    transaction.merchant,
                    style: const TextStyle(
                      fontFamily: TraceFonts.spaceGrotesk,
                      fontSize: 22,
                      fontWeight: FontWeight.w500,
                      color: TraceColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: palette.primary, width: 2),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: Text(
                      transaction.category.toUpperCase(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: palette.primary,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _DetailSection(
              title: 'EXTRACTED FIELDS',
              child: Column(
                children: [
                  _KeyValueRow(
                    label: 'total_amount',
                    value: formatInr(transaction.amount),
                    accent: palette.secondary,
                  ),
                  if (transaction.personalShareAmount != null)
                    _KeyValueRow(
                      label: 'my_part',
                      value: formatInr(transaction.personalShareAmount!),
                      accent: palette.secondary,
                    ),
                  _KeyValueRow(
                    label: 'merchant',
                    value: transaction.merchant.toUpperCase(),
                    accent: palette.secondary,
                  ),
                  _KeyValueRow(
                    label: 'direction',
                    value: transaction.direction.name,
                    accent: palette.secondary,
                  ),
                  _KeyValueRow(
                    label: 'date',
                    value: transaction.dateTime.toIso8601String(),
                    accent: palette.secondary,
                  ),
                  _KeyValueRow(
                    label: 'account_tag',
                    value: transaction.accountTag,
                    accent: palette.secondary,
                  ),
                  _KeyValueRow(
                    label: 'template',
                    value: transaction.templateId.isEmpty
                        ? 'UNRECOGNIZED'
                        : transaction.templateId,
                    accent: palette.secondary,
                  ),
                  _KeyValueRow(
                    label: 'sms_id',
                    value: transaction.smsId.isEmpty
                        ? 'manual'
                        : transaction.smsId,
                    accent: palette.secondary,
                    isLast: true,
                  ),
                ],
              ),
            ),
            _DetailSection(
              title: 'RAW SMS',
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: TraceColors.surface,
                  border: Border.all(color: TraceColors.border, width: 2),
                ),
                padding: const EdgeInsets.all(12),
                child: Text(
                  transaction.rawSmsBody,
                  style: monoStyle(
                    size: 11,
                    color: TraceColors.textMuted,
                    height: 1.5,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ACTIONS',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: TraceColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ActionTile(
                    label: 'Change Category',
                    icon: Icons.sell_outlined,
                    accent: palette.primary,
                    onTap: () => _openCategorySheet(context, ref, transaction),
                  ),
                  _ActionTile(
                    label: 'Mark as Self-Transfer',
                    icon: Icons.swap_horiz,
                    accent: palette.primary,
                    onTap: () async {
                      final confirmed = await _confirmSelfTransfer(
                        context,
                        transaction,
                      );
                      if (confirmed != true || !context.mounted) return;
                      controller.markSelfTransfer(transaction.id);
                      showTraceFeedback(
                        context,
                        message: 'Marked as self-transfer',
                        kind: TraceFeedbackKind.success,
                      );
                    },
                  ),
                  _ActionTile(
                    label: 'Edit Merchant Name',
                    icon: Icons.edit_outlined,
                    accent: palette.primary,
                    onTap: () => _editMerchant(context, ref, transaction),
                  ),
                  _ActionTile(
                    label: _isEmiInstallment(transaction)
                        ? 'Re-merge EMI'
                        : 'Split EMI',
                    icon: _isEmiInstallment(transaction)
                        ? Icons.merge_type_outlined
                        : Icons.calendar_month_outlined,
                    accent: palette.primary,
                    onTap: () => _isEmiInstallment(transaction)
                        ? _openEmiRemergeSheet(context, ref, transaction)
                        : _openEmiSheet(context, ref, transaction),
                  ),
                  _ActionTile(
                    label: 'Split with Friends',
                    icon: Icons.groups_outlined,
                    accent: palette.primary,
                    onTap: () =>
                        _openFriendSplitSheet(context, ref, transaction),
                  ),
                  _ActionTile(
                    label: 'Delete',
                    icon: Icons.delete_outline,
                    accent: TraceColors.error,
                    onTap: () => _confirmDelete(
                      context,
                      ref,
                      transaction,
                      relatedSms,
                      relatedCorrections,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openCategorySheet(
    BuildContext context,
    WidgetRef ref,
    TraceTransaction transaction,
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
                    'Change Category',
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
                            trailing: category == transaction.category
                                ? const Icon(
                                    Icons.check,
                                    color: TraceColors.textPrimary,
                                  )
                                : null,
                            onTap: () {
                              controller.updateTransactionCategory(
                                transaction.id,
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

  Future<void> _editMerchant(
    BuildContext context,
    WidgetRef ref,
    TraceTransaction transaction,
  ) async {
    final controller = TextEditingController(text: transaction.merchant);
    final renamed = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: TraceColors.surface,
        title: const Text(
          'Edit Merchant Name',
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

    if (renamed != null && renamed.isNotEmpty) {
      ref
          .read(traceAppControllerProvider.notifier)
          .renameMerchant(transaction.id, renamed);
      if (context.mounted) {
        showTraceFeedback(
          context,
          message: 'Merchant renamed',
          kind: TraceFeedbackKind.success,
        );
      }
    }
  }

  void _openEmiSheet(
    BuildContext context,
    WidgetRef ref,
    TraceTransaction transaction,
  ) {
    var months = 3;
    var startDate = transaction.dateTime;
    var isApplying = false;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: TraceColors.surface,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Split EMI',
                    style: TextStyle(
                      fontFamily: TraceFonts.spaceGrotesk,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: TraceColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    value: months,
                    dropdownColor: TraceColors.surface,
                    items: const [3, 6, 9, 12]
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text('$value months'),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setModalState(() => months = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: startDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now().add(
                          const Duration(days: 3650),
                        ),
                      );
                      if (picked != null) {
                        setModalState(
                          () => startDate = DateTime(
                            picked.year,
                            picked.month,
                            picked.day,
                            transaction.dateTime.hour,
                            transaction.dateTime.minute,
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text(_fullDateLabel(startDate)),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Each installment: ${formatInr((transaction.amount / months).round())}',
                    style: monoStyle(size: 12, color: TraceColors.textMuted),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: isApplying
                          ? null
                          : () async {
                              setModalState(() => isApplying = true);
                              showDialog<void>(
                                context: context,
                                barrierDismissible: false,
                                builder: (dialogContext) => const AlertDialog(
                                  backgroundColor: TraceColors.surface,
                                  content: Row(
                                    children: [
                                      SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      ),
                                      SizedBox(width: 14),
                                      Expanded(
                                        child: Text(
                                          'Creating EMI schedule and replacing the original transaction...',
                                          style: TextStyle(
                                            fontFamily: TraceFonts.spaceGrotesk,
                                            color: TraceColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                              await Future<void>.delayed(
                                const Duration(milliseconds: 250),
                              );
                              final installments = ref
                                  .read(traceAppControllerProvider.notifier)
                                  .splitTransactionIntoEmi(
                                    transactionId: transaction.id,
                                    months: months,
                                    startDate: startDate,
                                  );
                              if (!context.mounted) return;
                              Navigator.of(context, rootNavigator: true).pop();
                              Navigator.of(context).pop();
                              if (installments.isEmpty) {
                                showTraceFeedback(
                                  context,
                                  message: 'Could not create the EMI schedule.',
                                  kind: TraceFeedbackKind.error,
                                );
                                return;
                              }
                              showTraceFeedback(
                                context,
                                message:
                                    'Replaced the original transaction with ${installments.length} EMI entries from ${_fullDateLabel(installments.first.dateTime)} to ${_fullDateLabel(installments.last.dateTime)}.',
                                kind: TraceFeedbackKind.success,
                              );
                            },
                      child: const Text('Confirm'),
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

  void _openEmiRemergeSheet(
    BuildContext context,
    WidgetRef ref,
    TraceTransaction transaction,
  ) {
    var isApplying = false;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: TraceColors.surface,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Re-merge EMI',
                    style: TextStyle(
                      fontFamily: TraceFonts.spaceGrotesk,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: TraceColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'This will remove the EMI installments created by Track and recreate a single transaction.',
                    style: monoStyle(size: 12, color: TraceColors.textMuted),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Track will restore the original transaction details when possible. Older EMI splits will be merged back using the available installment data.',
                    style: monoStyle(size: 11, color: TraceColors.textMuted),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: isApplying
                          ? null
                          : () async {
                              setModalState(() => isApplying = true);
                              showDialog<void>(
                                context: context,
                                barrierDismissible: false,
                                builder: (dialogContext) => const AlertDialog(
                                  backgroundColor: TraceColors.surface,
                                  content: Row(
                                    children: [
                                      SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      ),
                                      SizedBox(width: 14),
                                      Expanded(
                                        child: Text(
                                          'Re-merging EMI installments back into one transaction...',
                                          style: TextStyle(
                                            fontFamily: TraceFonts.spaceGrotesk,
                                            color: TraceColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                              await Future<void>.delayed(
                                const Duration(milliseconds: 250),
                              );
                              final merged = ref
                                  .read(traceAppControllerProvider.notifier)
                                  .remergeEmiSplit(transaction.id);
                              if (!context.mounted) return;
                              Navigator.of(context, rootNavigator: true).pop();
                              Navigator.of(context).pop();
                              if (merged == null) {
                                showTraceFeedback(
                                  context,
                                  message: 'Could not re-merge this EMI split.',
                                  kind: TraceFeedbackKind.error,
                                );
                                return;
                              }
                              showTraceFeedback(
                                context,
                                message:
                                    'Re-merged the EMI schedule into ${merged.merchant} for ${formatInr(merged.amount)}.',
                                kind: TraceFeedbackKind.success,
                              );
                            },
                      child: const Text('Re-merge'),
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

  void _openFriendSplitSheet(
    BuildContext context,
    WidgetRef ref,
    TraceTransaction transaction,
  ) {
    final yourShareController = TextEditingController(
      text: '${transaction.personalShareAmount ?? transaction.amount}',
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: TraceColors.surface,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(context).viewInsets.bottom + 28,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Split with Friends',
                style: TextStyle(
                  fontFamily: TraceFonts.spaceGrotesk,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: TraceColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: yourShareController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'My part',
                  helperText: 'Total spent is ${formatInr(transaction.amount)}',
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Only your part will count toward monthly spend. You can change this later.',
                style: monoStyle(size: 12, color: TraceColors.textMuted),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    final yourShare = int.tryParse(
                      yourShareController.text.trim(),
                    );
                    if (yourShare == null ||
                        yourShare <= 0 ||
                        yourShare > transaction.amount) {
                      return;
                    }
                    ref
                        .read(traceAppControllerProvider.notifier)
                        .splitTransactionWithFriends(
                          transactionId: transaction.id,
                          yourShare: yourShare,
                        );
                    Navigator.of(context).pop();
                    showTraceFeedback(
                      context,
                      message: 'Friend split applied',
                      kind: TraceFeedbackKind.success,
                    );
                  },
                  child: const Text('Confirm'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<bool?> _confirmSelfTransfer(
    BuildContext context,
    TraceTransaction transaction,
  ) {
    return showDialog<bool>(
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
          '${transaction.merchant} will move to the Self Transfer category and will be excluded from monthly spend totals.',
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
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    TraceTransaction transaction,
    TraceRawSms? relatedSms,
    List<TraceCorrection> relatedCorrections,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: TraceColors.surface,
        title: const Text(
          'Delete Transaction?',
          style: TextStyle(
            fontFamily: TraceFonts.spaceGrotesk,
            color: TraceColors.textPrimary,
          ),
        ),
        content: const Text(
          'This action is irreversible unless you undo it immediately.',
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
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      ref
          .read(traceAppControllerProvider.notifier)
          .deleteTransaction(transaction.id);
      if (context.mounted) {
        showTraceFeedback(
          context,
          message: 'Transaction deleted',
          kind: TraceFeedbackKind.undo,
          actionLabel: 'UNDO',
          onAction: () => ref
              .read(traceAppControllerProvider.notifier)
              .restoreTransaction(
                transaction,
                sms: relatedSms,
                corrections: relatedCorrections,
              ),
        );
        Navigator.of(context).pop();
      }
    }
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton(this.context);

  final BuildContext context;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(border: Border.all(color: TraceColors.border)),
      child: IconButton(
        onPressed: () => Navigator.of(this.context).pop(),
        icon: const Icon(Icons.chevron_left, color: TraceColors.textMuted),
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: TraceColors.textMuted),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _KeyValueRow extends StatelessWidget {
  const _KeyValueRow({
    required this.label,
    required this.value,
    required this.accent,
    this.isLast = false,
  });

  final String label;
  final String value;
  final Color accent;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: TraceColors.surface)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: monoStyle(size: 12, color: accent)),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: monoStyle(size: 12, color: TraceColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.label,
    required this.icon,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: accent, width: 2),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          child: Row(
            children: [
              Icon(icon, size: 18, color: accent),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    fontFamily: TraceFonts.spaceGrotesk,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    letterSpacing: 0.6,
                    color: TraceColors.textPrimary,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: TraceColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

String _fullDateLabel(DateTime value) {
  const names = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${value.day} ${names[value.month - 1]} ${value.year}';
}

bool _isEmiInstallment(TraceTransaction transaction) {
  return transaction.templateId == 'EMI_SPLIT';
}

extension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
