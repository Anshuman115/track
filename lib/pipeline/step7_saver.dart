import '../data/trace/trace_models.dart';

TraceTransaction buildParsedTransaction({
  required String smsId,
  required String sender,
  required String merchant,
  required String category,
  required double amount,
  required TraceDirection direction,
  required DateTime receivedAt,
  required String dateLabel,
  required String accountTag,
  required String templateId,
  required String rawSmsBody,
  required bool isFlagged,
  required bool isSelfTransfer,
  String parsedBy = 'manual',
}) {
  return TraceTransaction(
    id: 'tx_${smsId.hashCode.abs()}',
    merchant: merchant,
    category: category,
    amount: amount.round(),
    direction: direction,
    dateLabel: dateLabel,
    dateTime: receivedAt,
    accountTag: accountTag,
    templateId: templateId,
    smsId: smsId,
    rawSmsBody: rawSmsBody,
    sender: sender,
    isFlagged: isFlagged,
    isSelfTransfer: isSelfTransfer,
    parsedBy: parsedBy,
  );
}
