/// Stable id for one message, so the same SMS is never stored twice.
String smsIdForBody(String body) =>
    'sms_${normalizeSmsText(body).hashCode.abs()}';

String normalizeSmsText(String input) {
  return input.replaceAll('\u00A0', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
}
