import '../data/trace/trace_models.dart';
import 'step1_sender_extractor.dart';

bool isDuplicateTransaction({
  required List<TraceTransaction> existingTransactions,
  required String senderFamily,
  required double amount,
  required DateTime receivedAt,
}) {
  final normalizedAmount = amount.round();
  return existingTransactions.any((transaction) {
    return extractSenderFamily(transaction.sender) == senderFamily &&
        transaction.amount == normalizedAmount &&
        transaction.dateTime.year == receivedAt.year &&
        transaction.dateTime.month == receivedAt.month &&
        transaction.dateTime.day == receivedAt.day &&
        transaction.dateTime.difference(receivedAt).inMinutes.abs() <= 60;
  });
}

bool isSelfTransfer({required String merchantRaw, required String rawBody}) {
  return false;
}
