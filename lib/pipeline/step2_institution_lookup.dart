import '../data/trace/trace_models.dart';

class TraceInstitutionLookupResult {
  const TraceInstitutionLookupResult.found(this.institution)
    : recognized = true;

  const TraceInstitutionLookupResult.unrecognized()
    : institution = null,
      recognized = false;

  final String? institution;
  final bool recognized;
}

TraceInstitutionLookupResult lookupInstitution({
  required String senderFamily,
  required List<TraceTemplate> templates,
}) {
  for (final template in _prioritizedTemplates(templates)) {
    if (_senderFamilyMatches(template.senderPattern, senderFamily)) {
      return TraceInstitutionLookupResult.found(template.institution);
    }
  }
  return const TraceInstitutionLookupResult.unrecognized();
}

String senderPatternFromFamily(String senderFamily) {
  final family = senderFamily.trim().toUpperCase();
  return '^(${RegExp.escape(family)})\$';
}

String senderFamilyFromPattern(String senderPattern) {
  final trimmed = senderPattern.trim();
  final exact = RegExp(r'^\^\((.+)\)\\\$$').firstMatch(trimmed);
  if (exact != null) {
    return exact.group(1)!.replaceAll(r'\', '');
  }
  final simple = trimmed
      .replaceAll('^', '')
      .replaceAll(r'\$', '')
      .replaceAll(RegExp(r'^\(|\)$'), '')
      .replaceAll(r'\', '')
      .trim();
  return simple.isEmpty ? trimmed : simple;
}

bool senderPatternLooksExactFamily(String senderPattern) {
  final family = senderFamilyFromPattern(senderPattern);
  return family == senderPatternFromFamily(family).replaceAll(r'\', '');
}

bool _senderFamilyMatches(String pattern, String senderFamily) {
  final candidate = senderFamily.trim().toUpperCase();
  try {
    return RegExp(pattern, caseSensitive: false).hasMatch(candidate);
  } catch (_) {
    return candidate == pattern.trim().toUpperCase();
  }
}

List<TraceTemplate> _prioritizedTemplates(List<TraceTemplate> templates) {
  final ordered = [...templates];
  ordered.sort((a, b) {
    final aRank = (!a.isPreloaded || a.isModified) ? 0 : 1;
    final bRank = (!b.isPreloaded || b.isModified) ? 0 : 1;
    if (aRank != bRank) return aRank.compareTo(bRank);
    return a.id.compareTo(b.id);
  });
  return ordered;
}
