import '../data/trace/trace_models.dart';
import 'step0_normalizer.dart';
import 'step1_sender_extractor.dart';
import 'step2_institution_lookup.dart';
import 'step3_template_matcher.dart';
import 'step4_intent_classifier.dart';
import 'step5_dupe_checker.dart';
import 'step6_category_resolver.dart';
import 'step7_saver.dart';

class TraceSmsInput {
  const TraceSmsInput({
    required this.sender,
    required this.body,
    required this.receivedAt,
    required this.smsId,
    required this.source,
  });

  final String sender;
  final String body;
  final DateTime receivedAt;
  final String smsId;
  final String source;
}

class TraceSmsPipelineResult {
  const TraceSmsPipelineResult({
    required this.status,
    required this.stage,
    required this.timeLabel,
    required this.receivedAt,
    required this.normalizedBody,
    required this.senderFamily,
    required this.templateId,
    required this.groups,
    this.transaction,
    this.reason,
    this.institution,
    this.compiledPattern,
    this.action,
    this.isDuplicate = false,
    this.isSelfTransfer = false,
  });

  final SmsStatus status;
  final String stage;
  final String timeLabel;
  final DateTime receivedAt;
  final String normalizedBody;
  final String senderFamily;
  final String templateId;
  final Map<String, String> groups;
  final TraceTransaction? transaction;
  final String? reason;
  final String? institution;
  final String? compiledPattern;
  final TracePipelineAction? action;
  final bool isDuplicate;
  final bool isSelfTransfer;
}

class TraceSmsPipeline {
  const TraceSmsPipeline();

  TraceSmsPipelineResult process({
    required TraceSmsInput input,
    required List<TraceTemplate> templates,
    required List<TraceTransaction> existingTransactions,
  }) {
    final timeLabel = _formatTimeLabel(input.receivedAt);

    final normalizedBody = normalizeSmsText(input.body);
    final senderFamily = extractSenderFamily(input.sender);
    final institutionLookup = lookupInstitution(
      senderFamily: senderFamily,
      templates: templates,
    );

    if (!institutionLookup.recognized ||
        institutionLookup.institution == null) {
      return TraceSmsPipelineResult(
        status: SmsStatus.unrecognized,
        stage: 'institution_lookup',
        timeLabel: timeLabel,
        receivedAt: input.receivedAt,
        normalizedBody: normalizedBody,
        senderFamily: senderFamily,
        templateId: '',
        groups: const {},
        reason: 'Sender family not found in the template store',
      );
    }

    final templateMatch = matchTemplate(
      institution: institutionLookup.institution!,
      normalizedBody: normalizedBody,
      templates: templates,
    );

    if (templateMatch == null) {
      return TraceSmsPipelineResult(
        status: SmsStatus.unrecognized,
        stage: 'template_match',
        timeLabel: timeLabel,
        receivedAt: input.receivedAt,
        normalizedBody: normalizedBody,
        senderFamily: senderFamily,
        institution: institutionLookup.institution,
        templateId: '',
        groups: const {},
        reason: 'No template matched this message body',
      );
    }

    final action = classifyIntent(templateMatch.template.intent);
    if (action == TracePipelineAction.discard) {
      return TraceSmsPipelineResult(
        status: SmsStatus.ignored,
        stage: 'intent_classify',
        timeLabel: timeLabel,
        receivedAt: input.receivedAt,
        normalizedBody: normalizedBody,
        senderFamily: senderFamily,
        institution: institutionLookup.institution,
        templateId: templateMatch.template.id,
        groups: templateMatch.groups,
        compiledPattern: templateMatch.compiledPattern,
        action: action,
        reason: 'Discarded by template intent',
      );
    }

    // The ledger only holds rupees, so a dollar amount must not be saved as is.
    if (templateMatch.currency != 'INR') {
      return TraceSmsPipelineResult(
        status: SmsStatus.unrecognized,
        stage: 'foreign_currency',
        timeLabel: timeLabel,
        receivedAt: input.receivedAt,
        normalizedBody: normalizedBody,
        senderFamily: senderFamily,
        institution: institutionLookup.institution,
        templateId: templateMatch.template.id,
        groups: templateMatch.groups,
        compiledPattern: templateMatch.compiledPattern,
        action: action,
        reason: 'Amount is in ${templateMatch.currency}, not rupees',
      );
    }

    final direction = action == TracePipelineAction.saveAndStop
        ? TraceDirection.credit
        : TraceDirection.debit;
    final merchant = templateMatch.merchantRaw.trim().isNotEmpty
        ? templateMatch.merchantRaw.trim()
        : _extractFallbackMerchant(normalizedBody, senderFamily);
    final duplicate = action == TracePipelineAction.proceed
        ? isDuplicateTransaction(
            existingTransactions: existingTransactions,
            senderFamily: senderFamily,
            amount: templateMatch.amount,
            receivedAt: input.receivedAt,
          )
        : false;
    final selfTransfer = action == TracePipelineAction.proceed
        ? isSelfTransfer(merchantRaw: merchant, rawBody: input.body)
        : false;
    final categoryResolution = resolveCategory(
      merchantRaw: merchant,
      direction: direction,
      isSelfTransfer: selfTransfer,
      templateCategory: templateMatch.category,
    );
    final transaction = buildParsedTransaction(
      smsId: input.smsId,
      sender: input.sender,
      merchant: merchant,
      category: categoryResolution.category,
      amount: templateMatch.amount,
      direction: direction,
      receivedAt: input.receivedAt,
      dateLabel: _formatDateLabel(input.receivedAt),
      accountTag: (templateMatch.accountTag ?? '').trim().isEmpty
          ? senderFamily
          : templateMatch.accountTag!.trim(),
      templateId: templateMatch.template.id,
      rawSmsBody: input.body,
      isFlagged: duplicate || categoryResolution.category == 'Uncategorized',
      isSelfTransfer:
          selfTransfer || categoryResolution.category == 'Self Transfer',
    );

    return TraceSmsPipelineResult(
      status: SmsStatus.parsed,
      stage: action == TracePipelineAction.saveAndStop
          ? 'save_and_stop'
          : 'save',
      timeLabel: timeLabel,
      receivedAt: input.receivedAt,
      normalizedBody: normalizedBody,
      senderFamily: senderFamily,
      institution: institutionLookup.institution,
      templateId: templateMatch.template.id,
      groups: templateMatch.groups,
      compiledPattern: templateMatch.compiledPattern,
      action: action,
      isDuplicate: duplicate,
      isSelfTransfer: selfTransfer,
      transaction: transaction,
    );
  }
}

String _extractFallbackMerchant(String body, String senderFamily) {
  final patterns = [
    RegExp(r'at (?<merchant>[A-Za-z0-9 @.&\-_/:]+)', caseSensitive: false),
    RegExp(r'to (?<merchant>[A-Za-z0-9 @.&\-_/:]+)', caseSensitive: false),
    RegExp(r'info:\s*(?<merchant>[A-Za-z0-9 @.&\-_/:]+)', caseSensitive: false),
    RegExp(
      r'on (?<merchant>[A-Za-z0-9 @.&\-_/:]+?) is successful',
      caseSensitive: false,
    ),
  ];
  for (final pattern in patterns) {
    final match = pattern.firstMatch(body);
    final merchant = match?.namedGroup('merchant')?.trim();
    if (merchant != null && merchant.isNotEmpty) {
      return merchant.replaceAll(RegExp(r'\s+'), ' ');
    }
  }
  return senderFamily;
}

String _formatDateLabel(DateTime when) =>
    '${when.day.toString().padLeft(2, '0')} ${_monthShort(when.month)} ${when.year}';

String _formatTimeLabel(DateTime when) =>
    '${when.hour.toString().padLeft(2, '0')}:${when.minute.toString().padLeft(2, '0')}';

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
