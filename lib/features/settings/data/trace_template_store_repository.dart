import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/template_pattern_compiler.dart';
import '../../../core/utils/template_store_json_normalizer.dart';
import '../../../data/hive/hive_service.dart';
import '../../../data/trace/trace_models.dart';
import '../../../pipeline/step1_sender_extractor.dart';
import '../../../pipeline/step2_institution_lookup.dart';

const bundledTemplatesAsset = 'assets/templates.json';

final traceTemplateStoreRepositoryProvider =
    Provider<TraceTemplateStoreRepository>((ref) {
      return TraceTemplateStoreRepository(HiveService.instance);
    });

class TraceTemplateStoreRepository {
  const TraceTemplateStoreRepository(this._hive);

  final HiveService _hive;

  /// The edited template JSON, or null while the bundled set is in use.
  String? readLocalJson() => _hive.isTemplateStoreLocalOverride()
      ? _hive.getTemplateStoreJson()
      : null;

  Future<void> saveLocalJson(String jsonString) async {
    await _hive.setTemplateStoreJson(jsonString);
    await _hive.setTemplateStoreLocalOverride(true);
  }

  Future<void> discardLocalJson() => _hive.setTemplateStoreLocalOverride(false);

  Future<String> readBundledJson() =>
      rootBundle.loadString(bundledTemplatesAsset);

  List<TraceTemplate> parseJsonString(String jsonString) {
    final normalized = normalizeTemplateStoreJson(
      jsonDecode(jsonString) as Map<String, dynamic>,
      compilePatterns: true,
    );
    final institutions =
        normalized['institutions'] as List<dynamic>? ?? const [];

    final templates = <TraceTemplate>[];
    for (final institution in institutions.whereType<Map>()) {
      final typedInstitution = Map<String, dynamic>.from(
        institution.cast<String, dynamic>(),
      );
      final institutionName = typedInstitution['name'] as String? ?? 'Unknown';
      final senders =
          (typedInstitution['senders'] as List<dynamic>? ?? const [])
              .map((entry) => entry.toString())
              .where((entry) => entry.trim().isNotEmpty)
              .toList();
      final senderPattern = _buildSenderPattern(senders);

      final rawTemplates =
          typedInstitution['templates'] as List<dynamic>? ?? const [];
      for (final template in rawTemplates.whereType<Map>()) {
        final typedTemplate = Map<String, dynamic>.from(
          template.cast<String, dynamic>(),
        );
        final intent = switch ((typedTemplate['intent'] as String? ?? 'IGNORE')
            .toUpperCase()) {
          'DEBIT' => TemplateIntent.debit,
          'CREDIT' => TemplateIntent.credit,
          _ => TemplateIntent.ignore,
        };
        final originalPattern = typedTemplate['pattern'] as String? ?? '';
        templates.add(
          TraceTemplate(
            id: typedTemplate['id'] as String? ?? '',
            institution: institutionName,
            senderPattern: senderPattern,
            intent: intent,
            accountTag: typedTemplate['forced_tag'] as String? ?? '',
            placeholderPattern: originalPattern,
            regexPattern: TemplatePatternCompiler.compile(originalPattern),
            forcedCategory: typedTemplate['category'] as String?,
            example: typedTemplate['example'] as String?,
            confidence: typedTemplate['confidence'] as String?,
            isPreloaded: true,
            isModified: false,
            version: normalized['version'] as int? ?? 1,
          ),
        );
      }
    }
    return templates;
  }

  List<TraceTemplate> parseOverrideTemplates() {
    final overrides = _hive.getAllParserOverrides();
    return overrides.values
        .map(
          (jsonString) => _traceTemplateFromOverrideMap(
            Map<String, dynamic>.from(
              jsonDecode(jsonString) as Map<String, dynamic>,
            ),
          ),
        )
        .whereType<TraceTemplate>()
        .toList();
  }

  Future<void> saveParserOverride(TraceTemplate template) {
    return _hive.setParserOverride(
      template.id,
      jsonEncode(_traceTemplateToOverrideMap(template)),
    );
  }

  Future<void> deleteParserOverride(String templateId) {
    return _hive.deleteParserOverride(templateId);
  }

  String encodeTemplates(List<TraceTemplate> templates) {
    final grouped = <String, List<TraceTemplate>>{};
    final senderMap = <String, String>{};
    for (final template in templates) {
      grouped.putIfAbsent(template.institution, () => []).add(template);
      senderMap[template.institution] = template.senderPattern;
    }

    final payload = {
      'version': 1,
      'last_updated': DateTime.now().toIso8601String(),
      'institutions': grouped.entries.map((entry) {
        final senderPattern = senderMap[entry.key] ?? '.*';
        return {
          'id': entry.key.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_'),
          'name': entry.key,
          'senders': [senderPattern],
          'templates': entry.value
              .map(
                (template) => {
                  'id': template.id,
                  'intent': template.intent.name.toUpperCase(),
                  'pattern': template.placeholderPattern,
                  if (template.forcedCategory != null)
                    'category': template.forcedCategory,
                  if (template.accountTag.isNotEmpty)
                    'forced_tag': template.accountTag,
                  if (template.confidence != null)
                    'confidence': template.confidence,
                  if (template.example != null) 'example': template.example,
                },
              )
              .toList(),
        };
      }).toList(),
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  String _buildSenderPattern(List<String> senders) {
    if (senders.isEmpty) return '.*';
    if (senders.length == 1) {
      final sender = senders.first;
      return _looksLikeRegex(sender) ? sender : '^(${RegExp.escape(sender)})\$';
    }
    return '^(${senders.map(RegExp.escape).join('|')})\$';
  }

  bool _looksLikeRegex(String pattern) {
    return RegExp(
      r'(\(\?:|\(\?<|\(\?=|\(\?!|\\[dDsSwW.]|\[[^\]]*\]|[+*{}|^$])',
    ).hasMatch(pattern);
  }

  TraceTemplate? _traceTemplateFromOverrideMap(Map<String, dynamic> map) {
    if (map.containsKey('senderPattern')) {
      return TraceTemplate.fromMap(map);
    }

    final senderFamily = (map['sender_family'] as String? ?? '').trim();
    final pattern = (map['pattern'] as String? ?? '').trim();
    final id = (map['id'] as String? ?? '').trim();
    if (senderFamily.isEmpty || pattern.isEmpty || id.isEmpty) {
      return null;
    }

    final institution =
        (map['institution_name'] as String? ??
                map['institution_id'] as String? ??
                senderFamily)
            .trim();
    final intent = switch ((map['intent'] as String? ?? 'IGNORE')
        .toUpperCase()) {
      'DEBIT' => TemplateIntent.debit,
      'CREDIT' => TemplateIntent.credit,
      _ => TemplateIntent.ignore,
    };

    return TraceTemplate(
      id: id,
      institution: institution,
      senderPattern: senderPatternFromFamily(senderFamily),
      intent: intent,
      accountTag: (map['forced_tag'] as String? ?? '').trim(),
      placeholderPattern: pattern,
      regexPattern: TemplatePatternCompiler.compile(pattern),
      forcedCategory: (map['category'] as String?)?.trim(),
      example: (map['example'] as String?)?.trim(),
      confidence: (map['confidence'] as String?)?.trim(),
      isPreloaded: false,
      isModified: true,
      version: (map['version'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> _traceTemplateToOverrideMap(TraceTemplate template) {
    final senderFamily = extractSenderFamily(
      senderFamilyFromPattern(template.senderPattern),
    );
    final institutionId = template.institution
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');

    return {
      'id': template.id,
      'institution_id': institutionId.isEmpty
          ? senderFamily.toLowerCase()
          : institutionId,
      'institution_name': template.institution,
      'sender_family': senderFamily,
      'intent': template.intent.name.toUpperCase(),
      'pattern': template.placeholderPattern,
      if ((template.forcedCategory ?? '').trim().isNotEmpty)
        'category': template.forcedCategory!.trim(),
      if (template.accountTag.trim().isNotEmpty)
        'forced_tag': template.accountTag.trim(),
      if ((template.example ?? '').trim().isNotEmpty)
        'example': template.example!.trim(),
      'confidence': (template.confidence ?? 'PERSONAL').trim(),
      'version': template.version,
    };
  }
}
