import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/track_parse_mode.dart';
import '../../ai/track_sms_filter.dart';
import '../../data/hive/hive_service.dart';
import '../../notifications/trace_notification_service.dart';
import '../../pipeline/step0_normalizer.dart';
import '../../pipeline/step1_sender_extractor.dart';
import '../../pipeline/trace_sms_pipeline.dart';
import 'trace_models.dart';
import 'trace_app_repository.dart';
import 'trace_app_state.dart';

final traceAppControllerProvider =
    NotifierProvider<TraceAppController, TraceAppState>(TraceAppController.new);

class TraceAppController extends Notifier<TraceAppState> {
  @override
  TraceAppState build() {
    return ref.watch(traceAppRepositoryProvider).read() ?? _emptyState;
  }

  void updateTransactionCategory(String transactionId, String category) {
    state = state.copyWith(
      transactions: [
        for (final transaction in state.transactions)
          if (transaction.id == transactionId)
            transaction.copyWith(
              category: category,
              isFlagged: false,
              isSelfTransfer: category == 'Self Transfer',
              parsedBy: _editedByUser,
            )
          else
            transaction,
      ],
      corrections: state.corrections
          .where((correction) => correction.transactionId != transactionId)
          .toList(),
    );
    _persist();
  }

  void addCategory(String name) {
    final normalized = name.trim();
    if (normalized.isEmpty ||
        state.categories.any(
          (entry) => entry.toLowerCase() == normalized.toLowerCase(),
        )) {
      return;
    }

    state = state.copyWith(
      categories: [...state.categories, normalized]..sort(),
    );
    _persist();
  }

  void renameCategory(String currentName, String nextName) {
    final normalized = nextName.trim();
    if (currentName.trim().isEmpty ||
        normalized.isEmpty ||
        currentName == normalized ||
        _lockedCategories.contains(currentName) ||
        state.categories.any(
          (entry) =>
              entry.toLowerCase() == normalized.toLowerCase() &&
              entry != currentName,
        )) {
      return;
    }

    final transactions = [
      for (final transaction in state.transactions)
        if (transaction.category == currentName)
          transaction.copyWith(
            category: normalized,
            isSelfTransfer: normalized == 'Self Transfer',
          )
        else
          transaction,
    ];
    final templates = [
      for (final template in state.templates)
        if (template.forcedCategory == currentName)
          template.copyWith(forcedCategory: normalized)
        else
          template,
    ];

    state = _normalizeState(
      state.copyWith(
        transactions: transactions,
        templates: templates,
        categories: [
          for (final category in state.categories)
            if (category == currentName) normalized else category,
        ],
      ),
    );
    rebuildCorrectionsFromRules();
  }

  void deleteCategory(String name) {
    if (_lockedCategories.contains(name) || !state.categories.contains(name)) {
      return;
    }

    final transactions = [
      for (final transaction in state.transactions)
        if (transaction.category == name)
          transaction.copyWith(category: 'Uncategorized', isSelfTransfer: false)
        else
          transaction,
    ];
    final templates = [
      for (final template in state.templates)
        if (template.forcedCategory == name)
          template.copyWith(forcedCategory: 'Uncategorized')
        else
          template,
    ];

    state = _normalizeState(
      state.copyWith(
        transactions: transactions,
        templates: templates,
        categories: state.categories.where((entry) => entry != name).toList(),
      ),
    );
    rebuildCorrectionsFromRules();
  }

  void markSelfTransfer(String transactionId) {
    state = state.copyWith(
      transactions: [
        for (final transaction in state.transactions)
          if (transaction.id == transactionId)
            transaction.copyWith(
              category: 'Self Transfer',
              isSelfTransfer: true,
              isFlagged: false,
              parsedBy: _editedByUser,
            )
          else
            transaction,
      ],
      corrections: state.corrections
          .where((correction) => correction.transactionId != transactionId)
          .toList(),
    );
    _persist();
  }

  void renameMerchant(String transactionId, String merchant) {
    state = state.copyWith(
      transactions: [
        for (final transaction in state.transactions)
          if (transaction.id == transactionId)
            transaction.copyWith(merchant: merchant, parsedBy: _editedByUser)
          else
            transaction,
      ],
    );
    _persist();
  }

  void restoreCorrection(TraceCorrection correction) {
    if (state.corrections.any((entry) => entry.id == correction.id)) return;
    state = state.copyWith(corrections: [correction, ...state.corrections]);
    _persist();
  }

  void restoreTransaction(
    TraceTransaction transaction, {
    TraceRawSms? sms,
    List<TraceCorrection> corrections = const [],
  }) {
    final transactions = [transaction, ...state.transactions]
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
    final rawSms =
        sms == null
              ? state.rawSms
              : [sms, ...state.rawSms.where((entry) => entry.id != sms.id)]
          ..sort((a, b) => b.receivedAt.compareTo(a.receivedAt));

    state = state.copyWith(
      transactions: transactions,
      rawSms: rawSms,
      corrections: [
        ...corrections.where(
          (entry) =>
              !state.corrections.any((existing) => existing.id == entry.id),
        ),
        ...state.corrections,
      ],
    );
    _persist();
  }

  void deleteTransaction(String transactionId) {
    state = state.copyWith(
      transactions: state.transactions
          .where((transaction) => transaction.id != transactionId)
          .toList(),
      corrections: state.corrections
          .where((correction) => correction.transactionId != transactionId)
          .toList(),
      rawSms: [
        for (final sms in state.rawSms)
          if (sms.linkedTransactionId == transactionId)
            sms.copyWith(linkedTransactionId: '')
          else
            sms,
      ],
    );
    _persist();
  }

  void dismissCorrection(String correctionId) {
    state = state.copyWith(
      corrections: state.corrections
          .where((correction) => correction.id != correctionId)
          .toList(),
    );
    _persist();
  }

  void addManualTransaction({
    required String merchant,
    required int amount,
    required String category,
    required TraceDirection direction,
    DateTime? dateTime,
  }) {
    final now = dateTime ?? DateTime.now();
    final transaction = TraceTransaction(
      id: 'tx_manual_${state.transactions.length + 1}_${now.microsecondsSinceEpoch}',
      merchant: merchant,
      category: category,
      amount: amount,
      direction: direction,
      dateLabel: _formatDateLabel(now),
      dateTime: now,
      accountTag: 'MANUAL',
      templateId: 'MANUAL_ENTRY',
      smsId: '',
      rawSmsBody: 'Manual entry',
      sender: 'MANUAL',
    );

    state = state.copyWith(
      transactions: [transaction, ...state.transactions]
        ..sort((a, b) => b.dateTime.compareTo(a.dateTime)),
    );
    _persist();
  }

  void rerunSms(String smsId) {
    final currentSms = state.rawSms
        .where((entry) => entry.id == smsId)
        .firstOrNull;
    if (currentSms == null) return;

    final remainingTransactions = state.transactions
        .where((entry) => entry.id != currentSms.linkedTransactionId)
        .toList();
    final remainingCorrections = state.corrections
        .where((entry) => entry.transactionId != currentSms.linkedTransactionId)
        .toList();
    final parsed = _parseMessage(
      currentSms.body,
      currentSms.sender,
      currentSms.receivedAt,
      templates: state.templates,
      existingTransactions: remainingTransactions,
      forcedSmsId: currentSms.id,
    );

    final transactions = [...remainingTransactions];
    final corrections = [...remainingCorrections];
    if (parsed.transaction != null) {
      transactions.insert(0, parsed.transaction!);
      corrections.addAll(
        _buildCorrectionsForTransaction(
          parsed.transaction!,
          existingTransactions: remainingTransactions,
        ),
      );
    }

    final rawSms = [
      for (final sms in state.rawSms)
        if (sms.id == currentSms.id)
          sms.copyWith(
            status: parsed.status,
            timeLabel: parsed.timeLabel,
            templateId: parsed.templateId,
            stage: parsed.stage,
            linkedTransactionId: parsed.transaction?.id ?? '',
          )
        else
          sms,
    ];

    state = state.copyWith(
      transactions: transactions
        ..sort((a, b) => b.dateTime.compareTo(a.dateTime)),
      corrections: corrections,
      rawSms: rawSms..sort((a, b) => b.receivedAt.compareTo(a.receivedAt)),
    );
    _recordAudit(
      smsId: currentSms.id,
      sender: currentSms.sender,
      body: currentSms.body,
      receivedAt: currentSms.receivedAt,
      result: parsed,
    );
    _syncUnrecognizedQueue(state.rawSms);
    _persist();
  }

  /// Parses every stored SMS again. Entries the user typed, edited, split,
  /// deleted or imported from AI JSON are left as they are.
  void rerunAllSms() {
    final rebuiltTransactions = state.transactions
        .where(_survivesRerun)
        .toList();
    final keptIds = {for (final entry in rebuiltTransactions) entry.id};
    final rebuiltRawSms = <TraceRawSms>[];

    for (final sms in state.rawSms) {
      final deletedByUser =
          sms.status == SmsStatus.parsed && sms.linkedTransactionId.isEmpty;
      if (deletedByUser || keptIds.contains(sms.linkedTransactionId)) {
        rebuiltRawSms.add(sms);
        continue;
      }
      final parsed = _parseMessage(
        sms.body,
        sms.sender,
        sms.receivedAt,
        templates: state.templates,
        existingTransactions: rebuiltTransactions,
        forcedSmsId: sms.id,
      );
      _recordAudit(
        smsId: sms.id,
        sender: sms.sender,
        body: sms.body,
        receivedAt: sms.receivedAt,
        result: parsed,
      );
      rebuiltRawSms.add(
        sms.copyWith(
          status: parsed.status,
          timeLabel: parsed.timeLabel,
          templateId: parsed.templateId,
          stage: parsed.stage,
          linkedTransactionId: parsed.transaction?.id ?? '',
        ),
      );
      if (parsed.transaction != null) {
        rebuiltTransactions.add(parsed.transaction!);
      }
    }

    state = state.copyWith(
      transactions: rebuiltTransactions
        ..sort((a, b) => b.dateTime.compareTo(a.dateTime)),
      rawSms: rebuiltRawSms
        ..sort((a, b) => b.receivedAt.compareTo(a.receivedAt)),
      corrections: _buildCorrectionsForTransactions(rebuiltTransactions),
    );
    _syncUnrecognizedQueue(state.rawSms);
    _persist();
  }

  void upsertTemplate(TraceTemplate template) {
    final templates = [
      for (final entry in state.templates)
        if (entry.id == template.id) template else entry,
    ];
    if (!templates.any((entry) => entry.id == template.id)) {
      templates.add(template);
    }
    state = state.copyWith(
      templates: templates,
      categories: _mergeTemplateCategories(state.categories, templates),
    );
    rerunAllSms();
  }

  void replaceTemplates(List<TraceTemplate> templates) {
    state = state.copyWith(
      templates: templates,
      categories: _mergeTemplateCategories(state.categories, templates),
    );
    rerunAllSms();
  }

  void rebuildCorrectionsFromRules() {
    state = state.copyWith(
      corrections: _buildCorrectionsForTransactions(state.transactions),
    );
    _persist();
  }

  List<TraceTransaction> splitTransactionIntoEmi({
    required String transactionId,
    required int months,
    required DateTime startDate,
  }) {
    if (months <= 1) return const [];

    final transaction = state.transactions
        .where((entry) => entry.id == transactionId)
        .firstOrNull;
    if (transaction == null) return const [];

    final baseAmount = transaction.amount ~/ months;
    final remainder = transaction.amount % months;
    final emiGroupId = transaction.id;
    final metadata = _encodeEmiMetadata(
      _EmiMetadata(
        originalTransactionId: transaction.id,
        originalMerchant: transaction.merchant,
        originalCategory: transaction.category,
        originalAmount: transaction.amount,
        originalDirection: transaction.direction,
        originalDateTime: transaction.dateTime,
        originalAccountTag: transaction.accountTag,
        originalTemplateId: transaction.templateId,
        originalSmsId: transaction.smsId,
        originalRawSmsBody: transaction.rawSmsBody,
        originalSender: transaction.sender,
        originalIsFlagged: transaction.isFlagged,
        originalIsSelfTransfer: transaction.isSelfTransfer,
        originalPersonalShareAmount: transaction.personalShareAmount,
      ),
    );
    final installments = <TraceTransaction>[];
    for (var index = 0; index < months; index++) {
      final month = DateTime(startDate.year, startDate.month + index);
      final maxDay = DateTime(month.year, month.month + 1, 0).day;
      final scheduledAt = DateTime(
        month.year,
        month.month,
        startDate.day.clamp(1, maxDay),
        startDate.hour,
        startDate.minute,
      );
      installments.add(
        TraceTransaction(
          id: 'emi_${emiGroupId}_${index + 1}',
          merchant: '${transaction.merchant} EMI ${index + 1}/$months',
          category: transaction.category,
          amount: baseAmount + (index < remainder ? 1 : 0),
          direction: transaction.direction,
          dateLabel: _formatDateLabel(scheduledAt),
          dateTime: scheduledAt,
          accountTag: transaction.accountTag,
          templateId: 'EMI_SPLIT',
          smsId: '',
          rawSmsBody:
              '${transaction.rawSmsBody}\n[EMI split from $emiGroupId]\n$metadata',
          sender: transaction.sender,
          isFlagged: transaction.isFlagged,
          isSelfTransfer: transaction.isSelfTransfer,
          personalShareAmount: transaction.personalShareAmount,
        ),
      );
    }

    final transactions = [
      ...state.transactions.where((entry) => entry.id != transactionId),
      ...installments,
    ]..sort((a, b) => b.dateTime.compareTo(a.dateTime));

    state = state.copyWith(
      transactions: transactions,
      corrections: _buildCorrectionsForTransactions(transactions),
      rawSms: [
        for (final sms in state.rawSms)
          if (sms.linkedTransactionId == transactionId)
            sms.copyWith(linkedTransactionId: installments.first.id)
          else
            sms,
      ],
    );
    _persist();
    return installments;
  }

  TraceTransaction? remergeEmiSplit(String transactionId) {
    final seed = state.transactions
        .where((entry) => entry.id == transactionId)
        .firstOrNull;
    if (seed == null) return null;

    final groupId = _extractEmiGroupId(seed);
    if (groupId == null) return null;

    final installments =
        state.transactions
            .where((entry) => _extractEmiGroupId(entry) == groupId)
            .toList()
          ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
    if (installments.length < 2) return null;

    final metadata = _extractEmiMetadata(installments.first);
    final fallback = installments.first;
    final mergedDateTime = metadata?.originalDateTime ?? fallback.dateTime;
    final mergedId = metadata?.originalTransactionId ?? groupId;
    final mergedTransaction = TraceTransaction(
      id: mergedId,
      merchant:
          metadata?.originalMerchant ?? _stripEmiSuffix(fallback.merchant),
      category: metadata?.originalCategory ?? fallback.category,
      amount:
          metadata?.originalAmount ??
          installments.fold<int>(0, (sum, entry) => sum + entry.amount),
      direction: metadata?.originalDirection ?? fallback.direction,
      dateLabel: _formatDateLabel(mergedDateTime),
      dateTime: mergedDateTime,
      accountTag: metadata?.originalAccountTag ?? fallback.accountTag,
      templateId: metadata?.originalTemplateId ?? 'EMI_REMERGE',
      smsId: metadata?.originalSmsId ?? fallback.smsId,
      rawSmsBody:
          metadata?.originalRawSmsBody ?? _stripEmiMarkers(fallback.rawSmsBody),
      sender: metadata?.originalSender ?? fallback.sender,
      isFlagged: metadata?.originalIsFlagged ?? fallback.isFlagged,
      isSelfTransfer:
          metadata?.originalIsSelfTransfer ?? fallback.isSelfTransfer,
      personalShareAmount:
          metadata?.originalPersonalShareAmount ?? fallback.personalShareAmount,
    );

    final installmentIds = installments.map((entry) => entry.id).toSet();
    final transactions = [
      ...state.transactions.where(
        (entry) => !installmentIds.contains(entry.id),
      ),
      mergedTransaction,
    ]..sort((a, b) => b.dateTime.compareTo(a.dateTime));

    state = state.copyWith(
      transactions: transactions,
      corrections: _buildCorrectionsForTransactions(transactions),
      rawSms: [
        for (final sms in state.rawSms)
          if (installmentIds.contains(sms.linkedTransactionId))
            sms.copyWith(linkedTransactionId: mergedTransaction.id)
          else
            sms,
      ],
    );
    _persist();
    return mergedTransaction;
  }

  void splitTransactionWithFriends({
    required String transactionId,
    required int yourShare,
  }) {
    if (yourShare <= 0) return;

    final transaction = state.transactions
        .where((entry) => entry.id == transactionId)
        .firstOrNull;
    if (transaction == null) return;
    if (yourShare > transaction.amount) return;

    final transactions = [
      for (final entry in state.transactions)
        if (entry.id == transactionId)
          entry.copyWith(
            personalShareAmount: yourShare,
            templateId: 'FRIEND_SPLIT',
          )
        else
          entry,
    ]..sort((a, b) => b.dateTime.compareTo(a.dateTime));

    state = state.copyWith(
      transactions: transactions,
      corrections: _buildCorrectionsForTransactions(transactions),
    );
    _persist();
  }

  void replaceState(TraceAppState incoming) {
    state = _normalizeState(incoming);
    _persist();
  }

  void mergeState(TraceAppState incoming) {
    final transactions = {
      for (final entry in state.transactions) entry.id: entry,
      for (final entry in incoming.transactions) entry.id: entry,
    }.values.toList();
    final templates = {
      for (final entry in state.templates) entry.id: entry,
      for (final entry in incoming.templates) entry.id: entry,
    }.values.toList();
    final rawSms = {
      for (final entry in state.rawSms) entry.id: entry,
      for (final entry in incoming.rawSms) entry.id: entry,
    }.values.toList();
    final categories = {...state.categories, ...incoming.categories}.toList();
    state = _normalizeState(
      TraceAppState(
        transactions: transactions,
        corrections: _buildCorrectionsForTransactions(transactions),
        templates: templates,
        rawSms: rawSms,
        categories: categories,
      ),
    );
    _persist();
  }

  void clearAllData() {
    state = state.copyWith(
      transactions: const [],
      corrections: const [],
      rawSms: const [],
    );
    _persist();
  }

  void ingestSmsPayloads(List<Map<String, dynamic>> received) {
    final payloads = const TrackSmsFilter().filter(received);
    if (payloads.isEmpty) return;
    if (ref.read(trackParseModeProvider) == TrackParseMode.autoAi) {
      _captureSmsForAiImport(payloads);
      return;
    }

    var transactions = [...state.transactions];
    var rawSms = [...state.rawSms];
    var corrections = [...state.corrections];

    for (final payload in payloads) {
      final body = (payload['body'] as String? ?? '').trim();
      final sender = (payload['sender'] as String? ?? '').trim();
      final datetimeString = (payload['datetime'] as String? ?? '').trim();
      if (body.isEmpty || sender.isEmpty) {
        continue;
      }

      final rawId = smsIdForBody(body);
      if (rawSms.any((sms) => sms.id == rawId)) {
        continue;
      }

      final receivedAt = DateTime.tryParse(datetimeString) ?? DateTime.now();
      final parsed = _parseMessage(
        body,
        sender,
        receivedAt,
        templates: state.templates,
        existingTransactions: transactions,
        forcedSmsId: rawId,
      );
      _recordAudit(
        smsId: rawId,
        sender: sender,
        body: body,
        receivedAt: receivedAt,
        result: parsed,
      );
      rawSms.insert(
        0,
        TraceRawSms(
          id: rawId,
          sender: sender,
          snippet: body.length > 96 ? '${body.substring(0, 96)}...' : body,
          body: body,
          status: parsed.status,
          timeLabel: parsed.timeLabel,
          receivedAt: receivedAt,
          templateId: parsed.templateId,
          stage: parsed.stage,
          linkedTransactionId: parsed.transaction?.id ?? '',
        ),
      );

      if (parsed.transaction != null) {
        transactions.insert(0, parsed.transaction!);
        corrections.addAll(
          _buildCorrectionsForTransaction(
            parsed.transaction!,
            existingTransactions: transactions.skip(1).toList(),
          ),
        );
        final source = (payload['source'] as String? ?? '').toLowerCase();
        if (source != 'bulk') {
          TraceNotificationService.instance.maybeNotifyNewTransaction(
            parsed.transaction!,
            categories: state.categories,
          );
        }
      }
    }

    state = state.copyWith(
      transactions: transactions
        ..sort((a, b) => b.dateTime.compareTo(a.dateTime)),
      rawSms: rawSms..sort((a, b) => b.receivedAt.compareTo(a.receivedAt)),
      corrections: corrections,
    );
    _syncUnrecognizedQueue(state.rawSms);
    _persist();
  }

  void addTransactionsWithRawSms({
    required List<TraceTransaction> incoming,
    required List<TraceRawSms> rawSmsEntries,
  }) {
    if (incoming.isEmpty && rawSmsEntries.isEmpty) return;
    final transactions = {
      for (final entry in state.transactions) entry.id: entry,
      for (final entry in incoming) entry.id: entry,
    }.values.toList()..sort((a, b) => b.dateTime.compareTo(a.dateTime));
    final rawSms = {
      for (final entry in state.rawSms) entry.id: entry,
      for (final entry in rawSmsEntries) entry.id: entry,
    }.values.toList()..sort((a, b) => b.receivedAt.compareTo(a.receivedAt));
    state = state.copyWith(
      transactions: transactions,
      rawSms: rawSms,
      corrections: _buildCorrectionsForTransactions(transactions),
    );
    final byId = {for (final entry in incoming) entry.id: entry};
    for (final sms in rawSmsEntries) {
      _recordAudit(
        smsId: sms.id,
        sender: sms.sender,
        body: sms.body,
        receivedAt: sms.receivedAt,
        result: _ParsedSmsResult(
          status: sms.status,
          timeLabel: sms.timeLabel,
          templateId: sms.templateId,
          stage: sms.stage,
          receivedAt: sms.receivedAt,
          transaction: byId[sms.linkedTransactionId],
        ),
      );
    }
    _syncUnrecognizedQueue(state.rawSms);
    _persist();
  }

  void _captureSmsForAiImport(List<Map<String, dynamic>> payloads) {
    final rawSms = [...state.rawSms];
    for (final payload in payloads) {
      final body = (payload['body'] as String? ?? '').trim();
      final sender = (payload['sender'] as String? ?? '').trim();
      final datetimeString = (payload['datetime'] as String? ?? '').trim();
      if (body.isEmpty || sender.isEmpty) continue;

      final rawId = smsIdForBody(body);
      if (rawSms.any((sms) => sms.id == rawId)) continue;

      final receivedAt = DateTime.tryParse(datetimeString) ?? DateTime.now();
      rawSms.insert(
        0,
        TraceRawSms(
          id: rawId,
          sender: sender,
          snippet: body.length > 96 ? '${body.substring(0, 96)}...' : body,
          body: body,
          status: SmsStatus.unrecognized,
          timeLabel: _formatTimeLabel(receivedAt),
          receivedAt: receivedAt,
          templateId: 'AI_IMPORT_REQUIRED',
          stage: 'ai_import_required',
          linkedTransactionId: '',
        ),
      );
      _recordAudit(
        smsId: rawId,
        sender: sender,
        body: body,
        receivedAt: receivedAt,
        result: _ParsedSmsResult(
          status: SmsStatus.unrecognized,
          timeLabel: _formatTimeLabel(receivedAt),
          templateId: 'AI_IMPORT_REQUIRED',
          stage: 'ai_import_required',
          receivedAt: receivedAt,
        ),
      );
    }

    state = state.copyWith(
      rawSms: rawSms..sort((a, b) => b.receivedAt.compareTo(a.receivedAt)),
    );
    _syncUnrecognizedQueue(state.rawSms);
    _persist();
  }

  TraceAppState _normalizeState(TraceAppState value) {
    return value.copyWith(
      transactions: [...value.transactions]
        ..sort((a, b) => b.dateTime.compareTo(a.dateTime)),
      rawSms: [...value.rawSms]
        ..sort((a, b) => b.receivedAt.compareTo(a.receivedAt)),
      templates: [...value.templates]..sort((a, b) => a.id.compareTo(b.id)),
      categories: [...value.categories]..sort(),
    );
  }

  void _persist() {
    ref.read(traceAppRepositoryProvider).save(state);
  }

  void _syncUnrecognizedQueue(List<TraceRawSms> rawSms) {
    final hive = HiveService.instance;
    unawaited(() async {
      await hive.clearUnrecognizedQueue();
      for (final sms in rawSms) {
        if (sms.status == SmsStatus.unrecognized ||
            sms.status == SmsStatus.failed) {
          await hive.appendToUnrecognizedQueue(sms.sender, sms.body);
        }
      }
    }());
  }

  void _recordAudit({
    required String smsId,
    required String sender,
    required String body,
    required DateTime receivedAt,
    required _ParsedSmsResult result,
  }) {
    final audit = <String, dynamic>{
      'id': smsId,
      'sender': sender,
      'body': body,
      'snippet': body.length > 96 ? '${body.substring(0, 96)}...' : body,
      'status': result.status.name,
      'time_label': result.timeLabel,
      'received_at': receivedAt.toIso8601String(),
      'template_id': result.templateId,
      'stage': result.stage,
      'linked_transaction_id': result.transaction?.id ?? '',
      'recorded_at_ms': DateTime.now().millisecondsSinceEpoch,
    };
    unawaited(HiveService.instance.putMessageAudit(smsId, audit));
  }
}

class _ParsedSmsResult {
  const _ParsedSmsResult({
    required this.status,
    required this.timeLabel,
    required this.templateId,
    required this.stage,
    required this.receivedAt,
    this.transaction,
  });

  final SmsStatus status;
  final String timeLabel;
  final String templateId;
  final String stage;
  final DateTime receivedAt;
  final TraceTransaction? transaction;
}

const _smsPipeline = TraceSmsPipeline();

_ParsedSmsResult _parseMessage(
  String body,
  String sender,
  DateTime receivedAt, {
  required List<TraceTemplate> templates,
  required List<TraceTransaction> existingTransactions,
  required String forcedSmsId,
}) {
  final result = _smsPipeline.process(
    input: TraceSmsInput(
      sender: sender,
      body: body,
      receivedAt: receivedAt,
      smsId: forcedSmsId,
      source: 'local',
    ),
    templates: templates,
    existingTransactions: existingTransactions,
  );

  return _ParsedSmsResult(
    status: result.status,
    timeLabel: result.timeLabel,
    templateId: result.templateId,
    stage: result.stage,
    receivedAt: result.receivedAt,
    transaction: result.transaction,
  );
}

List<TraceCorrection> _buildCorrectionsForTransaction(
  TraceTransaction transaction, {
  required List<TraceTransaction> existingTransactions,
}) {
  final corrections = <TraceCorrection>[];
  if (transaction.category == 'Uncategorized') {
    corrections.add(
      TraceCorrection(
        id: 'corr_${transaction.id}',
        type: CorrectionType.uncategorized,
        transactionId: transaction.id,
        label: 'UNCATEGORIZED',
        detail: 'Auto-parser could not confidently assign a category.',
        dateLabel: transaction.dateLabel,
        opacity: 0.7,
      ),
    );
  }
  if (transaction.amount >= 20000 &&
      transaction.direction == TraceDirection.debit) {
    corrections.add(
      TraceCorrection(
        id: 'corr_anomaly_${transaction.id}',
        type: CorrectionType.anomaly,
        transactionId: transaction.id,
        label: 'ANOMALY',
        detail: 'Large debit amount requires a quick sanity check.',
        dateLabel: transaction.dateLabel,
        opacity: 1,
      ),
    );
  }
  final hasDuplicate = existingTransactions.any(
    (entry) =>
        entry.id != transaction.id &&
        entry.direction == transaction.direction &&
        extractSenderFamily(entry.sender) ==
            extractSenderFamily(transaction.sender) &&
        entry.amount == transaction.amount &&
        entry.dateTime.year == transaction.dateTime.year &&
        entry.dateTime.month == transaction.dateTime.month &&
        entry.dateTime.day == transaction.dateTime.day &&
        entry.dateTime.difference(transaction.dateTime).inMinutes.abs() <= 60,
  );
  if (hasDuplicate) {
    corrections.add(
      TraceCorrection(
        id: 'corr_duplicate_${transaction.id}',
        type: CorrectionType.duplicate,
        transactionId: transaction.id,
        label: 'DUPLICATE',
        detail: 'Same bank and amount within an hour.',
        dateLabel: transaction.dateLabel,
        opacity: 0.5,
      ),
    );
  }
  return corrections;
}

List<TraceCorrection> _buildCorrectionsForTransactions(
  List<TraceTransaction> transactions,
) {
  final corrections = <TraceCorrection>[];
  for (var index = 0; index < transactions.length; index++) {
    corrections.addAll(
      _buildCorrectionsForTransaction(
        transactions[index],
        existingTransactions: [
          ...transactions.take(index),
          ...transactions.skip(index + 1),
        ],
      ),
    );
  }
  return corrections;
}

String _formatDateLabel(DateTime when) =>
    '${when.day.toString().padLeft(2, '0')} ${_monthShort(when.month)} ${when.year}';

String _formatTimeLabel(DateTime when) =>
    '${when.hour.toString().padLeft(2, '0')}:${when.minute.toString().padLeft(2, '0')}';

const _categories = <String>[
  'Food & Dining',
  'Transport',
  'Shopping',
  'Bills & Utilities',
  'Entertainment',
  'Friends & Shared',
  'Groceries',
  'Income',
  'Self Transfer',
  'Uncategorized',
];

const _lockedCategories = <String>{'Income', 'Self Transfer', 'Uncategorized'};

const _emptyState = TraceAppState(
  transactions: [],
  corrections: [],
  templates: [],
  rawSms: [],
  categories: _categories,
);

/// `parsedBy` value for entries the user corrected by hand.
const _editedByUser = 'edited';

bool _survivesRerun(TraceTransaction entry) =>
    entry.smsId.isEmpty ||
    entry.parsedBy == _editedByUser ||
    entry.parsedBy == 'ai_import' ||
    entry.templateId == 'FRIEND_SPLIT';

String _monthShort(int month) {
  const months = <String>[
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
  return months[month - 1];
}

String _encodeEmiMetadata(_EmiMetadata metadata) {
  return '[EMI_META:${jsonEncode(metadata.toMap())}]';
}

String? _extractEmiGroupId(TraceTransaction transaction) {
  if (transaction.templateId != 'EMI_SPLIT') {
    return null;
  }

  final marker = RegExp(
    r'\[EMI split from ([^\]]+)\]',
    caseSensitive: false,
  ).firstMatch(transaction.rawSmsBody);
  if (marker != null) {
    return marker.group(1);
  }

  final idMatch = RegExp(r'^emi_(.+)_\d+$').firstMatch(transaction.id);
  return idMatch?.group(1);
}

_EmiMetadata? _extractEmiMetadata(TraceTransaction transaction) {
  final match = RegExp(
    r'\[EMI_META:(.+)\]$',
  ).firstMatch(transaction.rawSmsBody.trim());
  if (match == null) {
    return null;
  }

  try {
    final decoded = jsonDecode(match.group(1)!) as Map<String, dynamic>;
    return _EmiMetadata.fromMap(decoded);
  } catch (_) {
    return null;
  }
}

String _stripEmiSuffix(String merchant) {
  return merchant.replaceFirst(RegExp(r'\s+EMI\s+\d+/\d+$'), '').trim();
}

String _stripEmiMarkers(String body) {
  return body
      .replaceAll(RegExp(r'\n\[EMI split from [^\]]+\]'), '')
      .replaceAll(RegExp(r'\n\[EMI_META:.+\]$'), '')
      .trim();
}

List<String> _mergeTemplateCategories(
  List<String> current,
  List<TraceTemplate> templates,
) {
  return {
    ...current,
    ...templates.map((template) => template.forcedCategory).whereType<String>(),
  }.toList()..sort();
}

extension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}

class _EmiMetadata {
  const _EmiMetadata({
    required this.originalTransactionId,
    required this.originalMerchant,
    required this.originalCategory,
    required this.originalAmount,
    required this.originalDirection,
    required this.originalDateTime,
    required this.originalAccountTag,
    required this.originalTemplateId,
    required this.originalSmsId,
    required this.originalRawSmsBody,
    required this.originalSender,
    required this.originalIsFlagged,
    required this.originalIsSelfTransfer,
    required this.originalPersonalShareAmount,
  });

  final String originalTransactionId;
  final String originalMerchant;
  final String originalCategory;
  final int originalAmount;
  final TraceDirection originalDirection;
  final DateTime originalDateTime;
  final String originalAccountTag;
  final String originalTemplateId;
  final String originalSmsId;
  final String originalRawSmsBody;
  final String originalSender;
  final bool originalIsFlagged;
  final bool originalIsSelfTransfer;
  final int? originalPersonalShareAmount;

  Map<String, dynamic> toMap() {
    return {
      'originalTransactionId': originalTransactionId,
      'originalMerchant': originalMerchant,
      'originalCategory': originalCategory,
      'originalAmount': originalAmount,
      'originalDirection': originalDirection.name,
      'originalDateTime': originalDateTime.toIso8601String(),
      'originalAccountTag': originalAccountTag,
      'originalTemplateId': originalTemplateId,
      'originalSmsId': originalSmsId,
      'originalRawSmsBody': originalRawSmsBody,
      'originalSender': originalSender,
      'originalIsFlagged': originalIsFlagged,
      'originalIsSelfTransfer': originalIsSelfTransfer,
      'originalPersonalShareAmount': originalPersonalShareAmount,
    };
  }

  factory _EmiMetadata.fromMap(Map<String, dynamic> map) {
    return _EmiMetadata(
      originalTransactionId: map['originalTransactionId'] as String,
      originalMerchant: map['originalMerchant'] as String,
      originalCategory: map['originalCategory'] as String,
      originalAmount: map['originalAmount'] as int,
      originalDirection: TraceDirection.values.byName(
        map['originalDirection'] as String,
      ),
      originalDateTime: DateTime.parse(map['originalDateTime'] as String),
      originalAccountTag: map['originalAccountTag'] as String,
      originalTemplateId: map['originalTemplateId'] as String,
      originalSmsId: map['originalSmsId'] as String,
      originalRawSmsBody: map['originalRawSmsBody'] as String,
      originalSender: map['originalSender'] as String,
      originalIsFlagged: map['originalIsFlagged'] as bool? ?? false,
      originalIsSelfTransfer: map['originalIsSelfTransfer'] as bool? ?? false,
      originalPersonalShareAmount: map['originalPersonalShareAmount'] as int?,
    );
  }
}
