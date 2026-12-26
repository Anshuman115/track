import 'package:flutter/foundation.dart';

import 'template_pattern_compiler.dart';

const Set<String> _directionIntents = {'DEBIT', 'CREDIT', 'IGNORE'};

Map<String, dynamic> normalizeTemplateStoreJson(
  Map<String, dynamic> raw, {
  bool compilePatterns = false,
}) {
  final institutions = (raw['institutions'] as List? ?? const [])
      .whereType<Map>()
      .map((institution) {
        final typedInstitution = Map<String, dynamic>.from(
          institution.cast<String, dynamic>(),
        );
        typedInstitution['templates'] = normalizeInstitutionTemplates(
          typedInstitution['templates'] as List? ?? const [],
          compilePatterns: compilePatterns,
        );
        return typedInstitution;
      })
      .toList();

  return {...raw, 'institutions': institutions};
}

List<Map<String, dynamic>> normalizeInstitutionTemplates(
  List rawTemplates, {
  bool compilePatterns = false,
}) {
  final actionable = <Map<String, dynamic>>[];
  final ignored = <Map<String, dynamic>>[];

  for (final template in rawTemplates.whereType<Map>()) {
    final typedTemplate = Map<String, dynamic>.from(
      template.cast<String, dynamic>(),
    );
    final normalized = _normalizeTemplate(typedTemplate);
    if (compilePatterns) {
      normalized['pattern'] = TemplatePatternCompiler.compile(
        normalized['pattern'] as String? ?? '',
      );
    }
    if ((normalized['intent'] as String?) == 'IGNORE') {
      ignored.add(normalized);
    } else {
      actionable.add(normalized);
    }
  }

  return [...actionable, ...ignored];
}

Map<String, dynamic> _normalizeTemplate(Map<String, dynamic> template) {
  final normalizedIntent = ((template['intent'] as String?) ?? '')
      .trim()
      .toUpperCase();
  final pattern = ((template['pattern'] as String?) ?? '').toLowerCase();
  final templateId = ((template['id'] as String?) ?? '').toLowerCase();

  if (_directionIntents.contains(normalizedIntent)) {
    template['intent'] = normalizedIntent;
    if (normalizedIntent == 'IGNORE') {
      template.remove('category');
    }
    return template;
  }

  final category = switch (normalizedIntent) {
    'REFUND' => 'Refund',
    'INVESTMENT' => 'Investment',
    'CC_BILL_PAYMENT' => 'Self Transfer',
    'FD' => 'FD',
    'SALARY' => 'Income',
    'WALLET_LOAD' => 'Wallet Load',
    _ => null,
  };

  final intent = switch (normalizedIntent) {
    'REFUND' || 'SALARY' => 'CREDIT',
    'CC_BILL_PAYMENT' || 'WALLET_LOAD' => 'DEBIT',
    'FD'
        when templateId.contains('confirm') ||
            pattern.contains('confirmed') ||
            pattern.contains('is created for rs') =>
      'IGNORE',
    'FD' => 'DEBIT',
    'CC_STATEMENT' || 'E_MANDATE' => 'IGNORE',
    'INVESTMENT' when pattern.contains('allotted') => 'IGNORE',
    'INVESTMENT'
        when templateId.contains('credit') ||
            templateId.contains('received') ||
            pattern.contains('credited') ||
            pattern.contains('received') =>
      'CREDIT',
    'INVESTMENT' => 'DEBIT',
    _ => 'IGNORE',
  };

  template['intent'] = intent;
  if (category != null && intent != 'IGNORE') {
    template['category'] = category;
  } else {
    template.remove('category');
  }

  return template;
}

@visibleForTesting
bool isIgnoreTemplate(Map<String, dynamic> template) =>
    ((template['intent'] as String?) ?? '').trim().toUpperCase() == 'IGNORE';
