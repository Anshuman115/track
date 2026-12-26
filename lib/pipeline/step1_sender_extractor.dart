String extractSenderFamily(String sender) {
  final parts = sender.trim().split('-');
  if (parts.length >= 2) {
    var family = parts.sublist(1).join('-');
    family = family.replaceAll(RegExp(r'-[A-Z]$'), '');
    return family.toUpperCase();
  }
  return sender.trim().toUpperCase();
}
