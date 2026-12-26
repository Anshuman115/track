import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../app/theme/trace_theme.dart';
import '../../../core/feedback/trace_feedback.dart';
import '../../../core/formatting/inr_formatter.dart';
import '../../../core/widgets/trace_loading.dart';
import '../../../core/widgets/trace_nav_rail.dart';
import '../../../data/hive/hive_service.dart';
import '../../../kotlin_bridge/android_sms_bridge.dart';
import '../../../data/trace/trace_app_controller.dart';
import '../../../data/trace/trace_insights.dart';
import '../../../data/trace/trace_models.dart';
import '../../onboarding/application/permission_health_provider.dart';
import '../../onboarding/application/user_profile_controller.dart';
import '../../transaction_detail/presentation/transaction_detail_screen.dart';

class LedgerScreen extends ConsumerStatefulWidget {
  const LedgerScreen({super.key});

  static const routePath = '/ledger';

  @override
  ConsumerState<LedgerScreen> createState() => _LedgerScreenState();
}

class _LedgerScreenState extends ConsumerState<LedgerScreen> {
  String _query = '';
  String _activeFilter = 'All';
  String _sortMode = 'Date Newest';
  late DateTime _selectedMonth;
  bool _routeSeedApplied = false;
  bool _busy = false;
  String _busyLabel = '';
  String? _busyDetail;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
    final savedMonth = _parseMonth(
      HiveService.instance.getLedgerSelectedMonth(),
    );
    if (savedMonth != null) {
      _selectedMonth = savedMonth;
    }
    _sortMode = HiveService.instance.getLedgerSortMode() ?? 'Date Newest';
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(traceAppControllerProvider);
    final permissionHealth = ref.watch(smsPermissionHealthProvider);
    final palette = Theme.of(context).colorScheme;
    final queryParameters = GoRouterState.of(context).uri.queryParameters;
    final seededCategory = queryParameters['category'];
    final seededMonth = _parseMonth(queryParameters['month']);
    if (!_routeSeedApplied && seededMonth != null) {
      _routeSeedApplied = true;
      _selectedMonth = seededMonth;
      HiveService.instance.setLedgerSelectedMonth(_monthKey(_selectedMonth));
    }
    final notificationDeprived = permissionHealth.value == false;

    final filtered = appState.transactions.where((transaction) {
      final matchesQuery =
          _query.isEmpty ||
          transaction.merchant.toLowerCase().contains(_query.toLowerCase()) ||
          transaction.amount.toString().contains(_query);
      final matchesFilter = switch (_activeFilter) {
        'Debits' => transaction.direction == TraceDirection.debit,
        'Credits' => transaction.direction == TraceDirection.credit,
        'Flagged' => transaction.isFlagged,
        _ => true,
      };
      final matchesCategory =
          seededCategory == null || transaction.category == seededCategory;
      final matchesMonth = isSameMonth(transaction.dateTime, _selectedMonth);
      return matchesQuery && matchesFilter && matchesCategory && matchesMonth;
    }).toList()..sort(_sortTransactions);

    final grouped = <String, List<TraceTransaction>>{};
    for (final transaction in filtered) {
      grouped.putIfAbsent(transaction.dateLabel, () => []).add(transaction);
    }
    final dateGrouped =
        _sortMode == 'Date Newest' || _sortMode == 'Date Oldest';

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
                          'LEDGER',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: TraceColors.textPrimary),
                        ),
                      ),
                      _TopAction(
                        icon: Icons.add,
                        color: palette.primary,
                        onTap: _openManualEntry,
                      ),
                      const SizedBox(width: 8),
                      _TopAction(
                        icon: Icons.calendar_month_outlined,
                        color: TraceColors.textMuted,
                        onTap: _pickMonth,
                      ),
                      const SizedBox(width: 8),
                      _TopAction(
                        icon: Icons.tune,
                        color: TraceColors.textMuted,
                        onTap: _openFilterMenu,
                      ),
                      const SizedBox(width: 8),
                      _TopAction(
                        icon: Icons.swap_vert,
                        color: TraceColors.textMuted,
                        onTap: _openSortMenu,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    onChanged: (value) => setState(() => _query = value),
                    style: const TextStyle(
                      fontFamily: TraceFonts.spaceGrotesk,
                      color: TraceColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search merchant or amount',
                      prefixIcon: Icon(
                        Icons.search,
                        color: _query.isEmpty
                            ? TraceColors.textMuted
                            : palette.primary,
                      ),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () => setState(() => _query = ''),
                              icon: const Icon(
                                Icons.close,
                                color: TraceColors.textMuted,
                              ),
                            ),
                    ),
                  ),
                ),
                SingleChildScrollView(
                  padding: const EdgeInsets.only(
                    left: 16,
                    right: 16,
                    bottom: 8,
                  ),
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children:
                        [
                              _monthLabel(_selectedMonth),
                              'All',
                              'Debits',
                              'Credits',
                              'Flagged',
                            ]
                            .map(
                              (chip) => Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: GestureDetector(
                                  onTap: chip == _monthLabel(_selectedMonth)
                                      ? _pickMonth
                                      : () => setState(
                                          () => _activeFilter = chip,
                                        ),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color:
                                            _activeFilter == chip ||
                                                chip ==
                                                    _monthLabel(_selectedMonth)
                                            ? palette.primary
                                            : TraceColors.border,
                                      ),
                                      color:
                                          _activeFilter == chip ||
                                              chip ==
                                                  _monthLabel(_selectedMonth)
                                          ? palette.primaryContainer
                                          : Colors.transparent,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    child: Text(
                                      chip.toUpperCase(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: _activeFilter == chip
                                                ? TraceColors.textPrimary
                                                : TraceColors.textMuted,
                                            fontSize: 10,
                                          ),
                                    ),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                  ),
                ),
                if (notificationDeprived)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: palette.primary, width: 2),
                      color: palette.primaryContainer,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'SMS permission is off. Showing your last known history until access is restored.',
                          style: TextStyle(
                            fontFamily: TraceFonts.spaceGrotesk,
                            color: TraceColors.textPrimary,
                            height: 1.4,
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
                                  _busy && _busyLabel == 'Restoring SMS access'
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
                              onPressed: _busy ? null : _reimportMissedHistory,
                              icon:
                                  _busy &&
                                      _busyLabel == 'Starting 6-month re-import'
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
                    ),
                  ),
                if (seededCategory != null || _sortMode != 'Date Newest')
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (seededCategory != null)
                          _ActivePill(label: seededCategory),
                        if (_sortMode != 'Date Newest')
                          _ActivePill(label: _sortMode),
                      ],
                    ),
                  ),
                Expanded(
                  child: filtered.isEmpty
                      ? ListView(
                          children: [
                            const SizedBox(height: 160),
                            Center(
                              child: Text(
                                appState.transactions.isEmpty
                                    ? 'No transactions yet'
                                    : 'No matching transactions',
                                style: const TextStyle(
                                  fontFamily: TraceFonts.spaceGrotesk,
                                  color: TraceColors.textMuted,
                                ),
                              ),
                            ),
                          ],
                        )
                      : dateGrouped
                      ? ListView(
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
                                      child: Text(
                                        entry.key.toUpperCase(),
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
                                              color: TraceColors.textMuted,
                                            ),
                                      ),
                                    ),
                                    ...entry.value.map(
                                      (transaction) => InkWell(
                                        onTap: () => context.push(
                                          '${TransactionDetailScreen.routeBase}/${transaction.id}',
                                        ),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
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
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        Flexible(
                                                          child: Text(
                                                            transaction
                                                                .merchant,
                                                            style: const TextStyle(
                                                              fontFamily: TraceFonts
                                                                  .spaceGrotesk,
                                                              fontSize: 15,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                              color: TraceColors
                                                                  .textPrimary,
                                                            ),
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                        ),
                                                        if (transaction
                                                            .isFlagged) ...[
                                                          const SizedBox(
                                                            width: 6,
                                                          ),
                                                          Icon(
                                                            Icons.flag,
                                                            size: 14,
                                                            color: palette
                                                                .secondary,
                                                          ),
                                                        ],
                                                      ],
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      transaction.category
                                                          .toUpperCase(),
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .labelSmall
                                                          ?.copyWith(
                                                            color: TraceColors
                                                                .textMuted,
                                                            fontSize: 10,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Row(
                                                children: [
                                                  Text(
                                                    transaction.direction ==
                                                            TraceDirection.debit
                                                        ? '↑'
                                                        : '↓',
                                                    style: monoStyle(
                                                      size: 14,
                                                      color: palette.primary,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment.end,
                                                    children: [
                                                      Text(
                                                        formatInr(
                                                          transaction.amount,
                                                        ),
                                                        style: monoStyle(
                                                          size: 14,
                                                          color: TraceColors
                                                              .textPrimary,
                                                          weight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                      if (transaction
                                                              .personalShareAmount !=
                                                          null)
                                                        Text(
                                                          'MY ${formatInr(transaction.personalShareAmount!)}',
                                                          style: monoStyle(
                                                            size: 10,
                                                            color: palette
                                                                .secondary,
                                                            weight:
                                                                FontWeight.w700,
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                              .toList(),
                        )
                      : ListView(
                          padding: const EdgeInsets.only(right: 56),
                          children: [
                            for (final transaction in filtered)
                              _LedgerTransactionTile(
                                transaction: transaction,
                                showDate: true,
                                accent: palette.primary,
                                secondary: palette.secondary,
                                onTap: () => context.push(
                                  '${TransactionDetailScreen.routeBase}/${transaction.id}',
                                ),
                              ),
                          ],
                        ),
                ),
              ],
            ),
            Positioned(
              right: 0,
              top: MediaQuery.of(context).size.height * 0.38,
              child: TraceNavRail(
                current: TraceDestination.ledger,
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

  void _openFilterMenu() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: TraceColors.surface,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Sort / Filter',
                    style: TextStyle(
                      fontFamily: TraceFonts.spaceGrotesk,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: TraceColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (final chip in ['All', 'Debits', 'Credits', 'Flagged'])
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        chip,
                        style: const TextStyle(
                          fontFamily: TraceFonts.spaceGrotesk,
                          color: TraceColors.textPrimary,
                        ),
                      ),
                      trailing: chip == _activeFilter
                          ? const Icon(
                              Icons.check,
                              color: TraceColors.textPrimary,
                            )
                          : null,
                      onTap: () {
                        setState(() => _activeFilter = chip);
                        Navigator.of(context).pop();
                      },
                    ),
                  const SizedBox(height: 10),
                  Text(
                    'MONTH',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: TraceColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () async {
                      Navigator.of(context).pop();
                      await _pickMonth();
                    },
                    icon: const Icon(Icons.calendar_month_outlined),
                    label: Text(_monthLabel(_selectedMonth)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openSortMenu() {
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
                'Sort Transactions',
                style: TextStyle(
                  fontFamily: TraceFonts.spaceGrotesk,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: TraceColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              for (final option in const [
                'Date Newest',
                'Date Oldest',
                'Amount High-Low',
                'Amount Low-High',
              ])
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    option,
                    style: const TextStyle(
                      fontFamily: TraceFonts.spaceGrotesk,
                      color: TraceColors.textPrimary,
                    ),
                  ),
                  trailing: option == _sortMode
                      ? const Icon(Icons.check, color: TraceColors.textPrimary)
                      : null,
                  onTap: () {
                    setState(() => _sortMode = option);
                    HiveService.instance.setLedgerSortMode(option);
                    Navigator.of(context).pop();
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _openManualEntry() {
    final merchantController = TextEditingController();
    final amountController = TextEditingController();
    String category = ref.read(traceAppControllerProvider).categories.first;
    TraceDirection direction = TraceDirection.debit;
    DateTime selectedDate = DateTime.now();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: TraceColors.surface,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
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
                    'Manual Transaction',
                    style: TextStyle(
                      fontFamily: TraceFonts.spaceGrotesk,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: TraceColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: merchantController,
                    decoration: const InputDecoration(hintText: 'Merchant'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(hintText: 'Amount'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: category,
                    dropdownColor: TraceColors.surface,
                    decoration: const InputDecoration(),
                    items: ref
                        .read(traceAppControllerProvider)
                        .categories
                        .map(
                          (item) => DropdownMenuItem<String>(
                            value: item,
                            child: Text(item),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setModalState(() => category = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<TraceDirection>(
                    segments: const [
                      ButtonSegment(
                        value: TraceDirection.debit,
                        label: Text('Debit'),
                      ),
                      ButtonSegment(
                        value: TraceDirection.credit,
                        label: Text('Credit'),
                      ),
                    ],
                    selected: {direction},
                    onSelectionChanged: (values) {
                      setModalState(() => direction = values.first);
                    },
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) {
                        setModalState(() => selectedDate = picked);
                      }
                    },
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text(_monthDayLabel(selectedDate)),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        final amount = int.tryParse(
                          amountController.text.trim(),
                        );
                        if (merchantController.text.trim().isEmpty ||
                            amount == null) {
                          return;
                        }
                        ref
                            .read(traceAppControllerProvider.notifier)
                            .addManualTransaction(
                              merchant: merchantController.text.trim(),
                              amount: amount,
                              category: category,
                              direction: direction,
                              dateTime: selectedDate,
                            );
                        Navigator.of(context).pop();
                      },
                      child: const Text('Save'),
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

  Future<void> _pickMonth() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedMonth,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: 'Choose ledger month',
    );
    if (picked == null) return;
    setState(() {
      _selectedMonth = DateTime(picked.year, picked.month);
      _routeSeedApplied = true;
    });
    await HiveService.instance.setLedgerSelectedMonth(
      _monthKey(_selectedMonth),
    );
  }

  int _sortTransactions(TraceTransaction a, TraceTransaction b) {
    switch (_sortMode) {
      case 'Date Oldest':
        return a.dateTime.compareTo(b.dateTime);
      case 'Amount High-Low':
        final amountOrder = b.amount.compareTo(a.amount);
        return amountOrder != 0
            ? amountOrder
            : b.dateTime.compareTo(a.dateTime);
      case 'Amount Low-High':
        final amountOrder = a.amount.compareTo(b.amount);
        return amountOrder != 0
            ? amountOrder
            : b.dateTime.compareTo(a.dateTime);
      case 'Date Newest':
      default:
        return b.dateTime.compareTo(a.dateTime);
    }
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

class _TopAction extends StatelessWidget {
  const _TopAction({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(border: Border.all(color: TraceColors.border)),
      child: IconButton(
        onPressed: onTap,
        icon: Icon(icon, color: color, size: 18),
      ),
    );
  }
}

class _ActivePill extends StatelessWidget {
  const _ActivePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: TraceColors.border),
        color: TraceColors.surface,
      ),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: TraceColors.textMuted,
          fontSize: 9,
        ),
      ),
    );
  }
}

class _LedgerTransactionTile extends StatelessWidget {
  const _LedgerTransactionTile({
    required this.transaction,
    required this.showDate,
    required this.accent,
    required this.secondary,
    required this.onTap,
  });

  final TraceTransaction transaction;
  final bool showDate;
  final Color accent;
  final Color secondary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: TraceColors.border)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.merchant,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: TraceFonts.spaceGrotesk,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: TraceColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    showDate
                        ? '${transaction.category.toUpperCase()} • ${transaction.dateLabel.toUpperCase()}'
                        : transaction.category.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: TraceColors.textMuted,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              transaction.direction == TraceDirection.debit ? '↑' : '↓',
              style: monoStyle(size: 14, color: accent),
            ),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatInr(transaction.amount),
                  style: monoStyle(
                    size: 14,
                    color: TraceColors.textPrimary,
                    weight: FontWeight.w600,
                  ),
                ),
                if (transaction.personalShareAmount != null)
                  Text(
                    'MY ${formatInr(transaction.personalShareAmount!)}',
                    style: monoStyle(
                      size: 10,
                      color: secondary,
                      weight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

DateTime? _parseMonth(String? value) {
  if (value == null || !RegExp(r'^\d{4}-\d{2}$').hasMatch(value)) return null;
  final parts = value.split('-');
  return DateTime(int.parse(parts[0]), int.parse(parts[1]));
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

String _monthDayLabel(DateTime value) {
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

String _monthKey(DateTime month) =>
    '${month.year.toString().padLeft(4, '0')}-${month.month.toString().padLeft(2, '0')}';
