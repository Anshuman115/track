import 'dart:convert';

import '../data/trace/trace_models.dart';
import '../data/trace/trace_app_state.dart';
import '../pipeline/step0_normalizer.dart';
import '../pipeline/step1_sender_extractor.dart';
import '../pipeline/step5_dupe_checker.dart';
import '../pipeline/step7_saver.dart';
import 'track_ai_result.dart';

class TrackJsonImportResult {
  const TrackJsonImportResult({
    required this.added,
    required this.skippedDuplicates,
    required this.skippedIgnored,
    required this.errors,
    required this.transactions,
    required this.rawSms,
  });

  final int added;
  final int skippedDuplicates;
  final int skippedIgnored;
  final List<String> errors;
  final List<TraceTransaction> transactions;
  final List<TraceRawSms> rawSms;

  bool get hasErrors => errors.isNotEmpty;
}

class TrackJsonImporter {
  const TrackJsonImporter();

  TrackJsonImportResult importJson({
    required String jsonString,
    required TraceAppState state,
  }) {
    final decoded = jsonDecode(jsonString);
    final entries = _entriesFromDecoded(decoded);
    final transactions = <TraceTransaction>[];
    final rawSms = <TraceRawSms>[];
    final errors = <String>[];
    var skippedDuplicates = 0;
    var skippedIgnored = 0;
    final known = {for (final sms in state.rawSms) sms.id: sms};

    for (var index = 0; index < entries.length; index++) {
      try {
        final entry = Map<String, dynamic>.from(entries[index] as Map);
        if (entry['isTransaction'] == false) {
          skippedIgnored++;
          continue;
        }
        final body =
            ((entry['rawSmsBody'] ?? entry['body'] ?? entry['sms']) as String?)
                ?.trim() ??
            '';
        final smsId = body.isEmpty
            ? 'import_${jsonEncode(entry).hashCode.abs()}'
            : smsIdForBody(body);
        final knownSms = known[smsId];
        final fallbackDate = knownSms?.receivedAt ?? _fallbackDate(entry);
        final parsed = TrackAiParsedData.fromMap(
          entry,
          categories: state.categories,
          fallbackDateTime: fallbackDate,
        );
        if (parsed.amount <= 0) {
          throw const FormatException('amount must be more than zero');
        }
        final rawSmsBody = body.isEmpty ? 'AI JSON import' : body;
        final receivedAt = parsed.dateTime ?? fallbackDate;
        final sender =
            knownSms?.sender ?? (entry['sender'] as String?) ?? 'AI_IMPORT';
        // A message Track already holds is a duplicate only if it has an
        // entry. For anything else, compare bank, amount and time.
        final alreadyInFile = rawSms.any((sms) => sms.id == smsId);
        final duplicate =
            alreadyInFile ||
            (knownSms != null
                ? knownSms.linkedTransactionId.isNotEmpty
                : isDuplicateTransaction(
                    existingTransactions: [
                      ...state.transactions,
                      ...transactions,
                    ],
                    senderFamily: extractSenderFamily(sender),
                    amount: parsed.amount,
                    receivedAt: receivedAt,
                  ));
        if (duplicate) {
          skippedDuplicates++;
          continue;
        }
        final transaction = buildParsedTransaction(
          smsId: smsId,
          sender: sender,
          merchant: parsed.merchant,
          category: parsed.isSelfTransfer ? 'Self Transfer' : parsed.category,
          amount: parsed.amount,
          direction: parsed.direction,
          receivedAt: receivedAt,
          dateLabel: _formatDateLabel(receivedAt),
          accountTag: parsed.accountTag ?? 'AI_IMPORT',
          templateId: 'AI_IMPORT',
          rawSmsBody: rawSmsBody,
          isFlagged: parsed.confidence == 'low',
          isSelfTransfer: parsed.isSelfTransfer,
          parsedBy: 'ai_import',
        );
        transactions.add(transaction);
        rawSms.add(
          TraceRawSms(
            id: smsId,
            sender: sender,
            snippet: rawSmsBody.length > 96
                ? '${rawSmsBody.substring(0, 96)}...'
                : rawSmsBody,
            body: rawSmsBody,
            status: SmsStatus.parsed,
            timeLabel: _formatTimeLabel(receivedAt),
            receivedAt: receivedAt,
            templateId: 'AI_IMPORT',
            stage: 'ai_import',
            linkedTransactionId: transaction.id,
          ),
        );
      } catch (error) {
        errors.add('Entry ${index + 1}: $error');
      }
    }

    return TrackJsonImportResult(
      added: transactions.length,
      skippedDuplicates: skippedDuplicates,
      skippedIgnored: skippedIgnored,
      errors: errors,
      transactions: transactions,
      rawSms: rawSms,
    );
  }

  List<dynamic> _entriesFromDecoded(dynamic decoded) {
    if (decoded is List<dynamic>) return decoded;
    if (decoded is Map<String, dynamic>) {
      final transactions = decoded['transactions'];
      if (transactions is List<dynamic>) return transactions;
      final items = decoded['items'];
      if (items is List<dynamic>) return items;
      final results = decoded['results'];
      if (results is List<dynamic>) return results;
    }
    return [decoded];
  }

  DateTime _fallbackDate(Map<String, dynamic> entry) {
    final raw =
        (entry['receivedAt'] as String?) ??
        (entry['datetime'] as String?) ??
        (entry['smsReceivedAt'] as String?);
    if (raw != null && raw.trim().isNotEmpty) {
      return DateTime.tryParse(raw.trim()) ?? DateTime.now();
    }
    return DateTime.now();
  }
}

String _formatDateLabel(DateTime when) =>
    '${when.day.toString().padLeft(2, '0')} ${_monthShort(when.month)} ${when.year}';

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

String _formatTimeLabel(DateTime when) =>
    '${when.hour.toString().padLeft(2, '0')}:${when.minute.toString().padLeft(2, '0')}';
