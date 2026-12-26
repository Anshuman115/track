import '../data/trace/trace_models.dart';

sealed class TrackAiResult {
  const TrackAiResult();
}

class AiParseSuccess extends TrackAiResult {
  const AiParseSuccess(this.data);

  final TrackAiParsedData data;
}

class AiParseIgnored extends TrackAiResult {
  const AiParseIgnored(this.reason);

  final String reason;
}

class AiParseFailure extends TrackAiResult {
  const AiParseFailure(this.error, {this.isNetworkError = false});

  final String error;
  final bool isNetworkError;
}

class TrackAiParsedData {
  const TrackAiParsedData({
    required this.direction,
    required this.amount,
    required this.merchant,
    required this.category,
    required this.isSelfTransfer,
    required this.confidence,
    this.accountTag,
    this.dateTime,
  });

  factory TrackAiParsedData.fromMap(
    Map<String, dynamic> map, {
    required List<String> categories,
    required DateTime fallbackDateTime,
  }) {
    final direction = ((map['direction'] as String?) ?? 'debit').toLowerCase();
    final amountValue = map['amount'];
    final amount = amountValue is num
        ? amountValue
        : num.tryParse(amountValue?.toString() ?? '') ?? 0;
    final rawCategory = ((map['category'] as String?) ?? 'Uncategorized')
        .trim();
    final matchedCategory = categories.firstWhere(
      (entry) => entry.toLowerCase() == rawCategory.toLowerCase(),
      orElse: () => 'Uncategorized',
    );
    final rawDateTime = (map['dateTime'] as String?)?.trim();

    return TrackAiParsedData(
      direction: direction == 'credit'
          ? TraceDirection.credit
          : TraceDirection.debit,
      amount: amount.toDouble(),
      merchant: ((map['merchant'] as String?) ?? 'Unknown').trim().isEmpty
          ? 'Unknown'
          : ((map['merchant'] as String?) ?? 'Unknown').trim(),
      category: matchedCategory,
      accountTag: (map['accountTag'] as String?)?.trim(),
      dateTime: rawDateTime == null || rawDateTime.isEmpty
          ? fallbackDateTime
          : DateTime.tryParse(rawDateTime) ?? fallbackDateTime,
      isSelfTransfer: map['isSelfTransfer'] == true,
      confidence: ((map['confidence'] as String?) ?? 'medium').toLowerCase(),
    );
  }

  final TraceDirection direction;
  final double amount;
  final String merchant;
  final String category;
  final String? accountTag;
  final DateTime? dateTime;
  final bool isSelfTransfer;
  final String confidence;
}
