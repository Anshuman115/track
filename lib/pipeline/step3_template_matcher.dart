import '../core/utils/template_pattern_compiler.dart';
import '../data/trace/trace_models.dart';

class TraceTemplateMatchResult {
  const TraceTemplateMatchResult({
    required this.template,
    required this.amount,
    required this.currency,
    required this.merchantRaw,
    required this.compiledPattern,
    required this.groups,
    this.accountTag,
    this.category,
  });

  final TraceTemplate template;
  final double amount;
  final String currency;
  final String merchantRaw;
  final String? accountTag;
  final String? category;
  final String compiledPattern;
  final Map<String, String> groups;
}

class TraceTemplateTestResult {
  const TraceTemplateTestResult({
    required this.compiledPattern,
    required this.match,
    this.groups = const {},
    this.error,
    this.reason,
  });

  final String compiledPattern;
  final TraceTemplateMatchResult? match;
  final Map<String, String> groups;
  final String? error;
  final String? reason;

  bool get matched => match != null;
}

TraceTemplateMatchResult? matchTemplate({
  required String institution,
  required String normalizedBody,
  required List<TraceTemplate> templates,
}) {
  for (final template in _prioritizedTemplates(templates)) {
    if (template.institution != institution) continue;
    final result = testTemplatePattern(
      template: template,
      body: normalizedBody,
    );
    if (result.match != null) {
      return result.match;
    }
  }
  return null;
}

TraceTemplateTestResult testTemplatePattern({
  required TraceTemplate template,
  required String body,
}) {
  final pattern = (template.regexPattern ?? '').trim().isNotEmpty
      ? template.regexPattern!.trim()
      : TemplatePatternCompiler.compile(template.placeholderPattern);

  try {
    final match = RegExp(pattern, caseSensitive: false).firstMatch(body);
    if (match == null) {
      return TraceTemplateTestResult(
        compiledPattern: pattern,
        match: null,
        reason: 'No match',
      );
    }

    String? safeGroup(String name) {
      try {
        return match.namedGroup(name);
      } catch (_) {
        return null;
      }
    }

    final groups = <String, String>{};
    for (final name in const [
      'amount',
      'merchant',
      'account',
      'currency',
      'date',
      'time',
      'tag',
    ]) {
      final value = (safeGroup(name) ?? '').trim();
      if (value.isNotEmpty) {
        groups[name == 'tag' ? 'account' : name] = value;
      }
    }

    final rawAmount = (safeGroup('amount') ?? '').replaceAll(',', '').trim();
    final parsedAmount = rawAmount.isEmpty ? null : double.tryParse(rawAmount);
    if (template.intent != TemplateIntent.ignore && parsedAmount == null) {
      return TraceTemplateTestResult(
        compiledPattern: pattern,
        match: null,
        groups: groups,
        reason: 'Match rejected: amount is missing or invalid',
      );
    }

    final merchant = (safeGroup('merchant') ?? '').trim();
    final accountTag = (safeGroup('account') ?? '').trim().isNotEmpty
        ? (safeGroup('account') ?? '').trim()
        : template.accountTag.trim().isEmpty
        ? null
        : template.accountTag.trim();
    final currency = (safeGroup('currency') ?? 'INR').trim().toUpperCase();

    return TraceTemplateTestResult(
      compiledPattern: pattern,
      groups: groups,
      match: TraceTemplateMatchResult(
        template: template,
        amount: parsedAmount ?? 0,
        currency: currency.isEmpty ? 'INR' : currency,
        merchantRaw: merchant,
        accountTag: accountTag,
        category: template.forcedCategory,
        compiledPattern: pattern,
        groups: groups,
      ),
    );
  } catch (error) {
    return TraceTemplateTestResult(
      compiledPattern: pattern,
      match: null,
      error: error.toString(),
      reason: 'Pattern error',
    );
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
