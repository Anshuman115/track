/// Decides which SMS Track may keep or put in an AI bundle.
///
/// Personal chats, OTPs and messages without an amount of money are dropped
/// before anything is stored or copied.
class TrackSmsFilter {
  const TrackSmsFilter();

  static final _amount = RegExp(
    r'(?:\brs\.?|\binr\.?|₹|\$|\b(?:usd|eur|gbp|sgd|aed))\s*[\d.]*\d'
    r'|\d\s*(?:rs|inr|rupees)\b',
    caseSensitive: false,
  );
  static final _otp = RegExp(
    r'\botp\b(?!\s*/\s*pin)|one[ -]time pass|\bpasscode\b|verification code',
    caseSensitive: false,
  );
  static final _moved = RegExp(
    r'\b(?:debited|credited|spent|sent|paid|received|deposited|transferred|'
    r'reversed|refunded|successful|processed)\b',
    caseSensitive: false,
  );
  static final _otpRequest = RegExp(
    r'\b(?:is|use|enter)\b.{0,25}\b(?:otp|passcode|code)\b'
    r'|\b(?:otp|passcode|code)\b\s*(?:is\b|for\b|to\b|:|\d)',
    caseSensitive: false,
  );
  static final _personNumber = RegExp(r'^\+?\d{10,}$');

  List<Map<String, dynamic>> filter(List<Map<String, dynamic>> messages) =>
      messages.where(shouldKeep).toList();

  bool shouldKeep(Map<String, dynamic> message) {
    final sender = ((message['sender'] as String?) ?? '').replaceAll(
      RegExp(r'[\s()-]'),
      '',
    );
    final body = (message['body'] as String?) ?? '';
    if (_personNumber.hasMatch(sender)) return false;
    if (!_amount.hasMatch(body)) return false;
    if (_otp.hasMatch(body) &&
        (_otpRequest.hasMatch(body) || !_moved.hasMatch(body))) {
      return false;
    }
    return true;
  }
}
