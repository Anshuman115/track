import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/trace_theme.dart';
import '../../../core/feedback/trace_feedback.dart';
import '../../../core/utils/template_pattern_compiler.dart';
import '../../../core/utils/template_store_json_normalizer.dart';
import '../../../core/widgets/trace_loading.dart';
import '../../../data/hive/hive_service.dart';
import '../../../data/trace/trace_app_controller.dart';
import '../../../data/trace/trace_models.dart';
import '../../../pipeline/step1_sender_extractor.dart';
import '../../../pipeline/step2_institution_lookup.dart';
import '../../../pipeline/step3_template_matcher.dart';
import '../../../pipeline/trace_sms_pipeline.dart';
import '../application/trace_template_store_controller.dart';
import '../data/trace_template_store_repository.dart';

class RawTemplateConsoleLaunchData {
  const RawTemplateConsoleLaunchData({
    this.template,
    this.seedSms,
    this.sectionIndex = 1,
  });

  final TraceTemplate? template;
  final TraceRawSms? seedSms;
  final int sectionIndex;
}

class RawTemplateJsonEditorScreen extends ConsumerStatefulWidget {
  const RawTemplateJsonEditorScreen({super.key, this.launchData});

  static const routePath = '/settings/parser';

  final RawTemplateConsoleLaunchData? launchData;

  @override
  ConsumerState<RawTemplateJsonEditorScreen> createState() =>
      _RawTemplateJsonEditorScreenState();
}

class _RawTemplateJsonEditorScreenState
    extends ConsumerState<RawTemplateJsonEditorScreen> {
  final _searchController = TextEditingController();
  final _rawJsonController = _JsonSyntaxController();
  final _templateIdController = TextEditingController();
  final _categoryController = TextEditingController();
  final _forcedTagController = TextEditingController();
  final _patternController = TextEditingController();
  final _exampleController = TextEditingController();
  final _testMessageController = TextEditingController();
  final _anySenderController = TextEditingController(text: 'VM-HDFCBK');
  final _anySmsController = TextEditingController();

  Map<String, dynamic>? _data;
  int? _selectedInstitutionIndex;
  int? _selectedTemplateIndex;
  int _selectedSectionIndex = 0;
  TraceTemplateTestResult? _testResult;
  TraceSmsPipelineResult? _anySmsResult;
  bool _syncingControls = false;
  bool _syncingRawEditor = false;
  bool _busy = false;
  String? _busyMessage;
  bool _launchApplied = false;
  Timer? _rawJsonWorkspaceDebounce;
  final Map<int, bool> _collapsedInstitutions = {};
  bool _hideIgnoreTemplates = true;
  String _selectedIntent = 'DEBIT';
  String _selectedConfidence = 'HIGH';

  static const _intentOptions = <String>['DEBIT', 'CREDIT', 'IGNORE'];
  static const _confidenceOptions = <String>['HIGH', 'MEDIUM', 'LOW'];

  @override
  void initState() {
    super.initState();
    _rawJsonController.addListener(_handleRawJsonChanged);
    _loadCurrentJson(preferDraft: true);
  }

  @override
  void dispose() {
    _rawJsonWorkspaceDebounce?.cancel();
    _searchController.dispose();
    _rawJsonController.dispose();
    _templateIdController.dispose();
    _categoryController.dispose();
    _forcedTagController.dispose();
    _patternController.dispose();
    _exampleController.dispose();
    _testMessageController.dispose();
    _anySenderController.dispose();
    _anySmsController.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentJson({bool preferDraft = false}) async {
    final hive = HiveService.instance;
    final draft = hive.getTemplateEditorDraftJson();
    if (preferDraft && draft != null && draft.trim().isNotEmpty) {
      try {
        _parseAndLoad(
          draft,
          message: 'Restored your local template workspace.',
        );
        return;
      } catch (_) {
        final currentJson = _currentTemplatesJson();
        try {
          _parseAndLoad(
            currentJson,
            message:
                'Loaded active template store. Your unsaved JSON draft is still in the editor.',
          );
          _syncingRawEditor = true;
          _rawJsonController.text = draft;
          _syncingRawEditor = false;
          return;
        } catch (error) {
          _setBanner('Could not load template JSON: $error', isError: true);
          return;
        }
      }
    }

    final jsonText = _currentTemplatesJson();
    try {
      _parseAndLoad(jsonText, message: 'Loaded current template store.');
    } catch (error) {
      _setBanner('Could not load template JSON: $error', isError: true);
    }
  }

  String _currentTemplatesJson() {
    final store = ref.read(traceTemplateStoreProvider);
    final repository = ref.read(traceTemplateStoreRepositoryProvider);
    final edited = repository.readLocalJson();
    if (edited != null) return edited;
    final templates = store.templates.isNotEmpty
        ? store.templates
        : ref.read(traceAppControllerProvider).templates;
    return repository.encodeTemplates(templates);
  }

  void _parseAndLoad(String jsonText, {String? message}) {
    final normalized = _normalizeJsonText(jsonText);
    _loadData(normalized, message: message);
    _applyLaunchSelectionIfNeeded();
  }

  Map<String, dynamic> _normalizeJsonText(String jsonText) {
    final raw = jsonDecode(jsonText);
    if (raw is! Map<String, dynamic>) {
      throw const FormatException('Top-level JSON must be an object.');
    }
    if (raw['institutions'] is! List) {
      throw const FormatException(
        "Expected top-level key 'institutions' to be an array.",
      );
    }
    return normalizeTemplateStoreJson(
      jsonDecode(jsonEncode(raw)) as Map<String, dynamic>,
    );
  }

  void _loadData(Map<String, dynamic> normalized, {String? message}) {
    final previousInstitutionId = (_currentInstitution()?['id'] as String?)
        ?.trim();
    final previousTemplateId = (_currentTemplate()?['id'] as String?)?.trim();

    final institutions = normalized['institutions'] as List? ?? const [];
    var institutionIndex = 0;
    if (previousInstitutionId != null && previousInstitutionId.isNotEmpty) {
      final found = institutions.indexWhere(
        (institution) =>
            ((institution as Map)['id'] as String? ?? '').trim() ==
            previousInstitutionId,
      );
      if (found >= 0) {
        institutionIndex = found;
      }
    }

    int? templateIndex;
    if (institutions.isNotEmpty) {
      final templates =
          ((institutions[institutionIndex] as Map)['templates'] as List?) ??
          const [];
      if (templates.isNotEmpty) {
        templateIndex = 0;
        if (previousTemplateId != null && previousTemplateId.isNotEmpty) {
          final found = templates.indexWhere(
            (template) =>
                ((template as Map)['id'] as String? ?? '').trim() ==
                previousTemplateId,
          );
          if (found >= 0) {
            templateIndex = found;
          }
        }
      }
    }

    setState(() {
      _data = normalized;
      _selectedInstitutionIndex = institutions.isEmpty
          ? null
          : institutionIndex;
      _selectedTemplateIndex = templateIndex;
      _testResult = null;
    });
    _syncRawEditor();
    _syncControllersFromSelection();
    _setBanner(
      message ??
          'Loaded ${institutions.length} institutions and ${_templateCount(normalized)} templates.',
    );
  }

  void _applyLaunchSelectionIfNeeded() {
    final launch = widget.launchData;
    if (_launchApplied || launch == null || _data == null) return;
    _launchApplied = true;
    _seedWorkspaceFromLaunch(launch);
  }

  void _syncRawEditor() {
    _syncingRawEditor = true;
    _rawJsonController.text = _data == null ? '' : _exportJson();
    _syncingRawEditor = false;
    unawaited(_persistDraftJson(_rawJsonController.text));
  }

  String _exportJson() {
    if (_data == null) return '';
    final normalized = normalizeTemplateStoreJson(
      jsonDecode(jsonEncode(_data)) as Map<String, dynamic>,
    );
    return const JsonEncoder.withIndent('  ').convert(normalized);
  }

  void _handleRawJsonChanged() {
    if (_syncingRawEditor) return;
    final rawJson = _rawJsonController.text;
    unawaited(_persistDraftJson(rawJson));
    _rawJsonWorkspaceDebounce?.cancel();
    _rawJsonWorkspaceDebounce = Timer(const Duration(milliseconds: 250), () {
      final trimmed = rawJson.trim();
      if (trimmed.isEmpty) return;
      try {
        final normalized = _normalizeJsonText(trimmed);
        if (!mounted) return;
        setState(() {
          _data = normalized;
        });
      } catch (_) {
        // Keep the raw draft intact while the user types invalid JSON.
      }
    });
  }

  Future<void> _persistDraftJson(String jsonText) {
    return HiveService.instance.setTemplateEditorDraftJson(jsonText);
  }

  Map<String, dynamic>? _currentInstitution() {
    final data = _data;
    final index = _selectedInstitutionIndex;
    if (data == null || index == null) return null;
    final institutions = data['institutions'] as List? ?? const [];
    if (index < 0 || index >= institutions.length) return null;
    return Map<String, dynamic>.from(institutions[index] as Map);
  }

  Map<String, dynamic>? _currentTemplate() {
    final institution = _currentInstitution();
    final index = _selectedTemplateIndex;
    if (institution == null || index == null) return null;
    final templates = institution['templates'] as List? ?? const [];
    if (index < 0 || index >= templates.length) return null;
    return Map<String, dynamic>.from(templates[index] as Map);
  }

  void _syncControllersFromSelection() {
    final template = _currentTemplate();
    _syncingControls = true;
    if (template == null) {
      _templateIdController.clear();
      _categoryController.clear();
      _forcedTagController.clear();
      _patternController.clear();
      _exampleController.clear();
      _testMessageController.clear();
      _selectedIntent = _intentOptions.first;
      _selectedConfidence = _confidenceOptions.first;
    } else {
      _templateIdController.text = (template['id'] as String?) ?? '';
      _categoryController.text = (template['category'] as String?) ?? '';
      _forcedTagController.text = (template['forced_tag'] as String?) ?? '';
      _patternController.text = (template['pattern'] as String?) ?? '';
      _exampleController.text = (template['example'] as String?) ?? '';
      _selectedIntent = ((template['intent'] as String?) ?? 'DEBIT').trim();
      _selectedConfidence = ((template['confidence'] as String?) ?? 'HIGH')
          .trim();
      if (!_intentOptions.contains(_selectedIntent)) {
        _selectedIntent = _intentOptions.first;
      }
      if (!_confidenceOptions.contains(_selectedConfidence)) {
        _selectedConfidence = _confidenceOptions.first;
      }
      _testMessageController.text = _exampleController.text;
    }
    _syncingControls = false;
  }

  void _seedWorkspaceFromLaunch(RawTemplateConsoleLaunchData launch) {
    final data = _data;
    if (data == null) return;

    final seedTemplate = launch.template;
    final seedSms = launch.seedSms;
    final senderFamily = seedTemplate != null
        ? extractSenderFamily(
            senderFamilyFromPattern(seedTemplate.senderPattern),
          )
        : seedSms != null
        ? extractSenderFamily(seedSms.sender)
        : '';
    final institutionName =
        (seedTemplate?.institution ?? senderFamily).trim().isEmpty
        ? 'Custom'
        : (seedTemplate?.institution ?? senderFamily).trim();
    final institutionId = _slugify(institutionName);
    final templateId = (seedTemplate?.id ?? '').trim().isNotEmpty
        ? seedTemplate!.id
        : _buildTemplateId(senderFamily);

    final institutions = data['institutions'] as List;
    var institutionIndex = institutions.indexWhere((rawInstitution) {
      final institution = Map<String, dynamic>.from(rawInstitution as Map);
      final institutionSenders =
          (institution['senders'] as List<dynamic>? ?? const [])
              .map((entry) => entry.toString().toUpperCase())
              .toList();
      return ((institution['id'] as String?) ?? '').trim() == institutionId ||
          ((institution['name'] as String?) ?? '').trim() == institutionName ||
          institutionSenders.contains(senderFamily.toUpperCase());
    });

    if (institutionIndex < 0) {
      institutions.insert(0, {
        'id': institutionId,
        'name': institutionName,
        'senders': [senderFamily],
        'templates': <Map<String, dynamic>>[],
      });
      institutionIndex = 0;
    }

    final institution = institutions[institutionIndex] as Map<String, dynamic>;
    final senders =
        institution.putIfAbsent('senders', () => <String>[]) as List;
    if (senderFamily.isNotEmpty &&
        !senders
            .map((entry) => entry.toString().toUpperCase())
            .contains(senderFamily.toUpperCase())) {
      senders.insert(0, senderFamily);
    }

    final templates =
        institution.putIfAbsent('templates', () => <Map<String, dynamic>>[])
            as List;
    final seededMap = <String, dynamic>{
      'id': templateId,
      'intent': (seedTemplate?.intent.name ?? 'debit').toUpperCase(),
      'pattern': seedTemplate?.placeholderPattern ?? '',
      'example': seedTemplate?.example ?? seedSms?.body ?? '',
      'confidence': seedTemplate?.confidence ?? 'PERSONAL',
      if ((seedTemplate?.forcedCategory ?? '').trim().isNotEmpty)
        'category': seedTemplate!.forcedCategory!.trim(),
      if ((seedTemplate?.accountTag ?? '').trim().isNotEmpty)
        'forced_tag': seedTemplate!.accountTag.trim(),
    };

    var templateIndex = templates.indexWhere(
      (rawTemplate) =>
          ((Map<String, dynamic>.from(rawTemplate as Map))['id'] as String? ??
                  '')
              .trim() ==
          templateId,
    );
    if (templateIndex < 0) {
      templates.insert(0, seededMap);
      templateIndex = 0;
    } else {
      templates[templateIndex] = {
        ...Map<String, dynamic>.from(templates[templateIndex] as Map),
        ...seededMap,
      };
    }

    setState(() {
      _selectedInstitutionIndex = institutionIndex;
      _selectedTemplateIndex = templateIndex;
      _selectedSectionIndex = launch.sectionIndex;
      _collapsedInstitutions[institutionIndex] = true;
      _testResult = null;
    });
    _syncRawEditor();
    _syncControllersFromSelection();
    _setBanner(
      seedSms != null
          ? 'Opened source SMS in the template console.'
          : 'Opened template in the template console.',
    );
  }

  void _selectTemplate(int institutionIndex, int templateIndex) {
    setState(() {
      _selectedInstitutionIndex = institutionIndex;
      _selectedTemplateIndex = templateIndex;
      _testResult = null;
    });
    _syncControllersFromSelection();
  }

  void _updateCurrentTemplate() {
    if (_syncingControls || _data == null) return;
    final institutionIndex = _selectedInstitutionIndex;
    final templateIndex = _selectedTemplateIndex;
    if (institutionIndex == null || templateIndex == null) return;

    final institutions = _data!['institutions'] as List;
    final institution = institutions[institutionIndex] as Map<String, dynamic>;
    final templates = institution['templates'] as List;
    final template = templates[templateIndex] as Map<String, dynamic>;
    final previousExample = (template['example'] as String? ?? '').trim();

    template['id'] = _templateIdController.text.trim();
    template['intent'] = _selectedIntent;
    template['confidence'] = _selectedConfidence;
    template['pattern'] = _patternController.text;
    template['example'] = _exampleController.text;

    final category = _categoryController.text.trim();
    if (category.isEmpty) {
      template.remove('category');
    } else {
      template['category'] = category;
    }

    final forcedTag = _forcedTagController.text.trim();
    if (forcedTag.isEmpty) {
      template.remove('forced_tag');
    } else {
      template['forced_tag'] = forcedTag;
    }

    final currentTestMessage = _testMessageController.text.trim();
    final nextExample = _exampleController.text.trim();
    if (currentTestMessage.isEmpty || currentTestMessage == previousExample) {
      _testMessageController.text = nextExample;
    }

    setState(() => _testResult = null);
    _syncRawEditor();
  }

  void _runTest() {
    final template = _selectedTraceTemplate();
    if (template == null) {
      _setBanner('Select a template before running the tester.', isError: true);
      return;
    }
    final message = _testMessageController.text.trim();
    if (message.isEmpty) {
      _setBanner(
        'Paste an SMS body to test the current template.',
        isError: true,
      );
      return;
    }

    setState(() {
      _testResult = testTemplatePattern(template: template, body: message);
    });
  }

  void _runLiveTest() {
    final template = _selectedTraceTemplate();
    final message = _testMessageController.text.trim();
    if (template == null || message.isEmpty) {
      setState(() => _testResult = null);
      return;
    }
    setState(() {
      _testResult = testTemplatePattern(template: template, body: message);
    });
  }

  void _runAnySmsTest() {
    final sender = _anySenderController.text.trim();
    final body = _anySmsController.text.trim();
    if (sender.isEmpty || body.isEmpty) {
      setState(() => _anySmsResult = null);
      return;
    }
    final appState = ref.read(traceAppControllerProvider);
    final result = const TraceSmsPipeline().process(
      input: TraceSmsInput(
        sender: sender,
        body: body,
        receivedAt: DateTime.now(),
        smsId: 'lab_preview_${DateTime.now().microsecondsSinceEpoch}',
        source: 'parser_labs',
      ),
      templates: appState.templates,
      existingTransactions: appState.transactions,
    );
    setState(() => _anySmsResult = result);
  }

  void _insertPlaceholder(String placeholder) {
    final original = _patternController.text;
    final selection = _patternController.selection;
    final hasSelection =
        selection.isValid &&
        selection.start >= 0 &&
        selection.end >= 0 &&
        selection.start <= original.length &&
        selection.end <= original.length;
    final start = hasSelection ? selection.start : original.length;
    final end = hasSelection ? selection.end : original.length;
    final updated = original.replaceRange(start, end, placeholder);
    _patternController.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: start + placeholder.length),
    );
    _updateCurrentTemplate();
  }

  TraceTemplate? _selectedTraceTemplate() {
    final institution = _currentInstitution();
    final template = _currentTemplate();
    if (institution == null || template == null) return null;

    final intent = switch (_selectedIntent.toUpperCase()) {
      'DEBIT' => TemplateIntent.debit,
      'CREDIT' => TemplateIntent.credit,
      _ => TemplateIntent.ignore,
    };

    return TraceTemplate(
      id: _templateIdController.text.trim().isEmpty
          ? '__preview__'
          : _templateIdController.text.trim(),
      institution:
          (institution['name'] as String?) ??
          (institution['id'] as String?) ??
          'Unknown',
      senderPattern: _senderPatternForInstitution(institution),
      intent: intent,
      accountTag: _forcedTagController.text.trim(),
      placeholderPattern: _patternController.text,
      regexPattern: TemplatePatternCompiler.compile(_patternController.text),
      forcedCategory: _categoryController.text.trim().isEmpty
          ? null
          : _categoryController.text.trim(),
      example: _exampleController.text.trim(),
      confidence: _selectedConfidence,
      isPreloaded: true,
      isModified: false,
    );
  }

  bool _selectedTemplateExistsAsPersonalOverride() {
    final templateId = (_currentTemplate()?['id'] as String?)?.trim();
    if (templateId == null || templateId.isEmpty) return false;
    return HiveService.instance.getAllParserOverrides().containsKey(templateId);
  }

  Future<void> _saveSelectedAsPersonalOverride() async {
    final template = _selectedTraceTemplate();
    if (template == null) {
      _setBanner(
        'Select a template before saving a personal override.',
        isError: true,
      );
      return;
    }
    if (template.placeholderPattern.trim().isEmpty) {
      _setBanner(
        'Add a pattern before saving a personal override.',
        isError: true,
      );
      return;
    }

    try {
      _beginBusy('Saving personal override');
      await ref
          .read(traceTemplateStoreProvider.notifier)
          .saveParserOverride(
            template.copyWith(
              isModified: true,
              isPreloaded: false,
              version: template.version + 1,
            ),
          );
      _setBanner('Saved selected template as a personal override.');
      if (!mounted) return;
      showTraceFeedback(
        context,
        message: 'Personal template saved',
        kind: TraceFeedbackKind.success,
      );
    } catch (error) {
      _setBanner('Could not save personal override: $error', isError: true);
    } finally {
      _endBusy();
    }
  }

  Future<void> _deleteSelectedPersonalOverride() async {
    final templateId = (_currentTemplate()?['id'] as String?)?.trim();
    if (templateId == null || templateId.isEmpty) {
      _setBanner(
        'Select a template before deleting a personal override.',
        isError: true,
      );
      return;
    }

    try {
      _beginBusy('Deleting personal override');
      await ref
          .read(traceTemplateStoreProvider.notifier)
          .deleteParserOverride(templateId);
      _setBanner(
        'Deleted personal override. Reload if you want to remove it from this workspace too.',
      );
      if (!mounted) return;
      showTraceFeedback(context, message: 'Personal template deleted');
    } catch (error) {
      _setBanner('Could not delete personal override: $error', isError: true);
    } finally {
      _endBusy();
    }
  }

  String _senderPatternForInstitution(Map<String, dynamic> institution) {
    final senders = (institution['senders'] as List<dynamic>? ?? const [])
        .map((entry) => entry.toString())
        .where((entry) => entry.trim().isNotEmpty)
        .toList();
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

  void _duplicateCurrentTemplate() {
    final data = _data;
    final institutionIndex = _selectedInstitutionIndex;
    final templateIndex = _selectedTemplateIndex;
    if (data == null || institutionIndex == null || templateIndex == null) {
      return;
    }

    final institutions = data['institutions'] as List;
    final institution = institutions[institutionIndex] as Map<String, dynamic>;
    final templates = institution['templates'] as List;
    final copy = Map<String, dynamic>.from(templates[templateIndex] as Map);
    copy['id'] = '${copy['id']}_copy';
    templates.insert(templateIndex + 1, copy);
    _syncRawEditor();
    _selectTemplate(institutionIndex, templateIndex + 1);
    _setBanner('Duplicated the selected template.');
  }

  void _deleteCurrentTemplate() {
    final data = _data;
    final institutionIndex = _selectedInstitutionIndex;
    final templateIndex = _selectedTemplateIndex;
    if (data == null || institutionIndex == null || templateIndex == null) {
      return;
    }

    final institutions = data['institutions'] as List;
    final institution = institutions[institutionIndex] as Map<String, dynamic>;
    final templates = institution['templates'] as List;
    templates.removeAt(templateIndex);

    setState(() {
      if (templates.isEmpty) {
        _selectedTemplateIndex = null;
      } else if (templateIndex >= templates.length) {
        _selectedTemplateIndex = templates.length - 1;
      }
      _testResult = null;
    });
    _syncRawEditor();
    _syncControllersFromSelection();
    _setBanner('Deleted the selected template.');
  }

  void _formatEditorJson() {
    final jsonText = _rawJsonController.text.trim();
    if (jsonText.isEmpty) {
      _setBanner('Nothing to format yet.', isError: true);
      return;
    }
    try {
      final parsed = jsonDecode(jsonText);
      _rawJsonController.text = const JsonEncoder.withIndent(
        '  ',
      ).convert(parsed);
      _setBanner('Formatted JSON in the editor.');
    } catch (error) {
      _setBanner('Could not format JSON: $error', isError: true);
    }
  }

  Future<void> _applyToApp() async {
    final jsonText = _rawJsonController.text.trim().isEmpty
        ? _exportJson()
        : _rawJsonController.text;
    try {
      _beginBusy('Applying parser JSON');
      await ref
          .read(traceTemplateStoreProvider.notifier)
          .applyLocalJson(jsonText);
      _parseAndLoad(jsonText, message: 'Applied template JSON to Track.');
      if (!mounted) return;
      showTraceFeedback(
        context,
        message: 'Template JSON applied and reprocessed',
        kind: TraceFeedbackKind.success,
      );
    } catch (error) {
      _setBanner('Could not apply JSON: $error', isError: true);
    } finally {
      _endBusy();
    }
  }

  Future<void> _runBusyTask(
    String label,
    Future<void> Function() action,
  ) async {
    if (_busy) return;
    _beginBusy(label);
    try {
      await action();
    } finally {
      _endBusy();
    }
  }

  void _beginBusy(String label) {
    if (!mounted) return;
    setState(() {
      _busy = true;
      _busyMessage = label;
    });
  }

  void _endBusy() {
    if (!mounted) return;
    setState(() {
      _busy = false;
      _busyMessage = null;
    });
  }

  Future<void> _copyJson() async {
    await Clipboard.setData(ClipboardData(text: _exportJson()));
    if (!mounted) return;
    showTraceFeedback(context, message: 'Template JSON copied');
  }

  Future<void> _pasteJsonFromClipboard() async {
    final data = await Clipboard.getData('text/plain');
    final pasted = (data?.text ?? '').trim();
    if (pasted.isEmpty) {
      _setBanner('Clipboard does not contain JSON text.', isError: true);
      return;
    }
    _rawJsonController.text = pasted;
    _loadFromEditor();
  }

  void _clearEditorWorkspace() {
    setState(() {
      _rawJsonController.clear();
      _data = null;
      _selectedInstitutionIndex = null;
      _selectedTemplateIndex = null;
      _testResult = null;
      _collapsedInstitutions.clear();
      _anySmsResult = null;
    });
    _syncControllersFromSelection();
    unawaited(_persistDraftJson(''));
    _setBanner('Cleared the in-app JSON workspace.');
  }

  void _loadFromEditor() {
    final jsonText = _rawJsonController.text.trim();
    if (jsonText.isEmpty) {
      _setBanner('Paste JSON into the editor first.', isError: true);
      return;
    }
    try {
      _parseAndLoad(jsonText, message: 'Loaded JSON from the in-app editor.');
    } catch (error) {
      _setBanner('Could not load JSON from editor: $error', isError: true);
    }
  }

  void _setBanner(String message, {bool isError = false}) {
    if (!mounted) return;
    showTraceFeedback(
      context,
      message: message,
      kind: isError ? TraceFeedbackKind.error : TraceFeedbackKind.info,
    );
  }

  List<_FilteredInstitution> _filteredInstitutions() {
    final data = _data;
    if (data == null) return const [];
    final query = _searchController.text.trim().toLowerCase();
    final institutions = data['institutions'] as List? ?? const [];
    if (query.isEmpty) {
      return [
        for (var i = 0; i < institutions.length; i++)
          _FilteredInstitution(
            institution: Map<String, dynamic>.from(institutions[i] as Map),
            index: i,
          ),
      ];
    }

    final filtered = <_FilteredInstitution>[];
    for (var i = 0; i < institutions.length; i++) {
      final institution = Map<String, dynamic>.from(institutions[i] as Map);
      final templates = (institution['templates'] as List? ?? const [])
          .map((template) => Map<String, dynamic>.from(template as Map))
          .toList();
      final institutionHaystack = [
        institution['name'],
        institution['id'],
        ...(institution['senders'] as List? ?? const []),
      ].join(' ').toLowerCase();
      final matchingIds = <String>{};
      for (final template in templates) {
        final haystack = [
          template['id'],
          template['intent'],
          template['pattern'],
          template['example'],
          template['category'],
        ].join(' ').toLowerCase();
        if (haystack.contains(query)) {
          matchingIds.add((template['id'] as String?) ?? '');
        }
      }
      if (institutionHaystack.contains(query) || matchingIds.isNotEmpty) {
        filtered.add(
          _FilteredInstitution(
            institution: institution,
            index: i,
            filteredTemplateIds: matchingIds.isEmpty ? null : matchingIds,
          ),
        );
      }
    }
    return filtered;
  }

  bool _isInstitutionExpanded(int index) =>
      _collapsedInstitutions[index] ?? false;

  void _toggleInstitution(int index) {
    setState(() {
      _collapsedInstitutions[index] = !_isInstitutionExpanded(index);
    });
  }

  _ValidationSummary _validateData() {
    final data = _data;
    if (data == null) return const _ValidationSummary();

    final duplicateInstitutionIds = <String>[];
    final duplicateTemplateIds = <String>[];
    final badPatterns = <_PatternIssue>[];
    final institutionCounts = <String, int>{};
    final templateCounts = <String, int>{};

    final institutions = data['institutions'] as List? ?? const [];
    for (final rawInstitution in institutions) {
      final institution = Map<String, dynamic>.from(rawInstitution as Map);
      final institutionId = (institution['id'] as String? ?? '').trim();
      if (institutionId.isNotEmpty) {
        institutionCounts[institutionId] =
            (institutionCounts[institutionId] ?? 0) + 1;
      }
      final templates = institution['templates'] as List? ?? const [];
      for (final rawTemplate in templates) {
        final template = Map<String, dynamic>.from(rawTemplate as Map);
        final templateId = (template['id'] as String? ?? '').trim();
        if (templateId.isNotEmpty) {
          templateCounts[templateId] = (templateCounts[templateId] ?? 0) + 1;
        }
        try {
          RegExp(
            TemplatePatternCompiler.compile(
              (template['pattern'] as String? ?? '').trim(),
            ),
            caseSensitive: false,
          );
        } catch (error) {
          badPatterns.add(
            _PatternIssue(
              institutionId: institutionId,
              templateId: templateId,
              error: error.toString(),
            ),
          );
        }
      }
    }

    institutionCounts.forEach((id, count) {
      if (count > 1) duplicateInstitutionIds.add(id);
    });
    templateCounts.forEach((id, count) {
      if (count > 1) duplicateTemplateIds.add(id);
    });

    return _ValidationSummary(
      duplicateInstitutionIds: duplicateInstitutionIds,
      duplicateTemplateIds: duplicateTemplateIds,
      badPatterns: badPatterns,
    );
  }

  int _templateCount(Map<String, dynamic> data) {
    final institutions = data['institutions'] as List? ?? const [];
    return institutions.fold<int>(
      0,
      (sum, institution) =>
          sum + (((institution as Map)['templates'] as List?)?.length ?? 0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredInstitutions = _filteredInstitutions();
    final validation = _validateData();
    final totalInstitutions = (_data?['institutions'] as List?)?.length ?? 0;
    final totalTemplates = _data == null ? 0 : _templateCount(_data!);
    final overlayVisible = _busy;
    final overlayLabel = _busyMessage ?? 'Updating parser workspace';

    return Scaffold(
      backgroundColor: TraceColors.background,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Column(
              children: [
                const _ConsoleTopBar(title: 'Template Console'),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _SectionChip(
                        label: 'BROWSE',
                        selected: _selectedSectionIndex == 0,
                        onTap: () => setState(() => _selectedSectionIndex = 0),
                      ),
                      _SectionChip(
                        label: 'EDIT',
                        selected: _selectedSectionIndex == 1,
                        onTap: () => setState(() => _selectedSectionIndex = 1),
                      ),
                      _SectionChip(
                        label: 'TEST',
                        selected: _selectedSectionIndex == 2,
                        onTap: () => setState(() => _selectedSectionIndex = 2),
                      ),
                      _SectionChip(
                        label: 'JSON',
                        selected: _selectedSectionIndex == 3,
                        onTap: () => setState(() => _selectedSectionIndex = 3),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _ActionButton(
                        label: 'Reload',
                        icon: Icons.refresh,
                        loading:
                            overlayVisible &&
                            overlayLabel == 'Reloading parser workspace',
                        onPressed: _busy
                            ? null
                            : () => _runBusyTask(
                                'Reloading parser workspace',
                                _loadCurrentJson,
                              ),
                      ),
                      _ActionButton(
                        label: 'Apply',
                        icon: Icons.save,
                        loading:
                            overlayVisible &&
                            overlayLabel == 'Applying parser JSON',
                        onPressed: _busy ? null : _applyToApp,
                      ),
                      _ActionButton(
                        label: 'Format JSON',
                        icon: Icons.auto_fix_high,
                        onPressed: _busy ? null : _formatEditorJson,
                      ),
                      _ActionButton(
                        label: 'Strip Ignores',
                        icon: Icons.filter_alt_off_outlined,
                        onPressed: _busy || _data == null
                            ? null
                            : _stripIgnoreTemplates,
                      ),
                      _ActionButton(
                        label: 'Load Editor',
                        icon: Icons.upload_file,
                        onPressed: _busy ? null : _loadFromEditor,
                      ),
                      _ActionButton(
                        label: 'Copy JSON',
                        icon: Icons.copy,
                        onPressed: _busy || _data == null ? null : _copyJson,
                      ),
                      _ActionButton(
                        label: 'Paste JSON',
                        icon: Icons.content_paste,
                        onPressed: _busy ? null : _pasteJsonFromClipboard,
                      ),
                      _ActionButton(
                        label: 'Clear',
                        icon: Icons.close,
                        onPressed: _busy ? null : _clearEditorWorkspace,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _StatPill(label: '$totalInstitutions inst'),
                      _StatPill(label: '$totalTemplates tmpl'),
                      _StatPill(
                        label: _hideIgnoreTemplates
                            ? 'ignores hidden'
                            : 'ignores shown',
                      ),
                      _StatPill(
                        label: '${validation.badPatterns.length} err',
                        color: validation.badPatterns.isNotEmpty
                            ? TraceColors.error
                            : TraceColors.border,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _selectedSectionIndex == 2
                      ? _buildWorkshopSection()
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                          children: switch (_selectedSectionIndex) {
                            0 => [_buildBrowseSection(filteredInstitutions)],
                            1 => [_buildEditSection()],
                            _ => [_buildJsonSection(validation)],
                          },
                        ),
                ),
              ],
            ),
            TraceLoadingOverlay(
              visible: overlayVisible,
              label: overlayLabel,
              detail: 'Please wait while Track updates your parser workspace.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrowseSection(List<_FilteredInstitution> institutions) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          style: const TextStyle(
            fontFamily: TraceFonts.spaceGrotesk,
            color: TraceColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: 'Search institution, sender, template, pattern',
            prefixIcon: const Icon(Icons.search, color: TraceColors.textMuted),
            suffixIcon: _searchController.text.isEmpty
                ? null
                : IconButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.close, color: TraceColors.textMuted),
                  ),
          ),
        ),
        const SizedBox(height: 10),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Hide IGNORE templates'),
          subtitle: const Text(
            'Keeps Parser Labs focused on templates that create ledger entries.',
          ),
          value: _hideIgnoreTemplates,
          onChanged: (value) => setState(() => _hideIgnoreTemplates = value),
        ),
        const SizedBox(height: 10),
        if (_data == null)
          const _EmptyCard(
            message: 'Load template JSON to browse institutions.',
          )
        else if (institutions.isEmpty)
          const _EmptyCard(message: 'No institutions matched your search.')
        else
          Column(
            children: [
              for (final item in institutions) ...[
                _InstitutionCard(
                  item: item,
                  expanded: _isInstitutionExpanded(item.index),
                  hideIgnoreTemplates: _hideIgnoreTemplates,
                  selectedInstitutionIndex: _selectedInstitutionIndex,
                  selectedTemplateIndex: _selectedTemplateIndex,
                  onSelectTemplate: _selectTemplate,
                  onToggleInstitution: _toggleInstitution,
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
      ],
    );
  }

  void _stripIgnoreTemplates() {
    final data = _data;
    if (data == null) return;
    var removed = 0;
    final institutions = data['institutions'] as List? ?? const [];
    for (final rawInstitution in institutions) {
      final institution = rawInstitution as Map<String, dynamic>;
      final templates = institution['templates'] as List? ?? const [];
      final kept = <dynamic>[];
      for (final template in templates) {
        final typed = Map<String, dynamic>.from(template as Map);
        final intent = ((typed['intent'] as String?) ?? '').toUpperCase();
        if (intent == 'IGNORE') {
          removed++;
        } else {
          kept.add(template);
        }
      }
      institution['templates'] = kept;
    }
    setState(() {
      _hideIgnoreTemplates = true;
      _selectedTemplateIndex = null;
      _testResult = null;
    });
    _syncRawEditor();
    _syncControllersFromSelection();
    _setBanner('Removed $removed IGNORE templates from this JSON workspace.');
  }

  Widget _buildSelectionSummary() {
    final institution = _currentInstitution();
    final template = _currentTemplate();
    if (institution == null || template == null) {
      return const _EmptyCard(
        message: 'Select a template from Browse to start editing.',
      );
    }

    final senders = (institution['senders'] as List<dynamic>? ?? const [])
        .map((entry) => entry.toString())
        .where((entry) => entry.trim().isNotEmpty)
        .toList();
    final exampleSms = ((template['example'] as String?) ?? '').trim();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(
          color: Theme.of(context).colorScheme.primary,
          width: 1.5,
        ),
        color: TraceColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${institution['name']} • ${(template['id'] as String?) ?? ''}',
            style: monoStyle(
              size: 12,
              color: TraceColors.textPrimary,
              weight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _CompactBadge(
                label: ((template['intent'] as String?) ?? '').toUpperCase(),
                mono: false,
              ),
              if (((template['confidence'] as String?) ?? '').trim().isNotEmpty)
                _CompactBadge(
                  label: 'conf ${(template['confidence'] as String).trim()}',
                  mono: false,
                ),
              if (senders.isNotEmpty)
                _CompactBadge(label: senders.join(', '), mono: true),
            ],
          ),
          if (exampleSms.isNotEmpty) ...[
            const SizedBox(height: 12),
            _FieldLabel('Example SMS'),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                border: Border.all(color: TraceColors.border),
                color: const Color(0xFF0D0F0E),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                exampleSms,
                style: monoStyle(
                  size: 11,
                  color: TraceColors.textMuted,
                  height: 1.6,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEditSection() {
    final institution = _currentInstitution();
    final template = _currentTemplate();
    if (institution == null || template == null) {
      return const _EmptyCard(
        message:
            'Pick a template from Browse first. Then this screen will tell you exactly what to edit.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSelectionSummary(),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: TraceColors.border),
            color: TraceColors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionLabel('EDIT TEMPLATE'),
              const SizedBox(height: 12),
              _FieldLabel('Template ID'),
              const SizedBox(height: 8),
              _EditorField(
                controller: _templateIdController,
                onChanged: (_) => _updateCurrentTemplate(),
                compact: true,
                mono: true,
              ),
              const SizedBox(height: 12),
              _FieldLabel('Intent'),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (var i = 0; i < _intentOptions.length; i++) ...[
                    Expanded(
                      child: _ChoicePill(
                        label: _intentOptions[i],
                        selected: _selectedIntent == _intentOptions[i],
                        large: true,
                        onTap: () {
                          setState(() => _selectedIntent = _intentOptions[i]);
                          _updateCurrentTemplate();
                        },
                      ),
                    ),
                    if (i != _intentOptions.length - 1)
                      const SizedBox(width: 8),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              _FieldLabel('Pattern'),
              const SizedBox(height: 8),
              _EditorField(
                controller: _patternController,
                onChanged: (_) => _updateCurrentTemplate(),
                maxLines: 4,
                mono: true,
                compact: true,
                hintText:
                    'Use simple placeholders like <amount>, <merchant>, <date>, <tag>',
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final placeholder in const [
                    '<amount>',
                    '<merchant>',
                    '<tag>',
                    '<date>',
                    '<ref>',
                  ])
                    _ChoicePill(
                      label: placeholder,
                      selected: false,
                      mono: true,
                      onTap: () => _insertPlaceholder(placeholder),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              _FieldLabel('Example'),
              const SizedBox(height: 8),
              _EditorField(
                controller: _exampleController,
                onChanged: (_) => _updateCurrentTemplate(),
                maxLines: 4,
                mono: true,
                compact: true,
              ),
              const SizedBox(height: 12),
              _FieldLabel('Category (optional)'),
              const SizedBox(height: 8),
              _ChevronEditorField(
                controller: _categoryController,
                onChanged: (_) => _updateCurrentTemplate(),
                hintText: 'Shopping',
              ),
              const SizedBox(height: 12),
              _FieldLabel('Forced Tag (optional)'),
              const SizedBox(height: 8),
              _EditorField(
                controller: _forcedTagController,
                onChanged: (_) => _updateCurrentTemplate(),
                mono: true,
                compact: true,
              ),
              const SizedBox(height: 12),
              _FieldLabel('Confidence'),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (var i = 0; i < _confidenceOptions.length; i++) ...[
                    Expanded(
                      child: _ChoicePill(
                        label: _confidenceOptions[i],
                        selected: _selectedConfidence == _confidenceOptions[i],
                        large: true,
                        onTap: () {
                          setState(
                            () => _selectedConfidence = _confidenceOptions[i],
                          );
                          _updateCurrentTemplate();
                        },
                      ),
                    ),
                    if (i != _confidenceOptions.length - 1)
                      const SizedBox(width: 8),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _busy ? null : _saveSelectedAsPersonalOverride,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: TraceLoadingButtonContent(
                    label: _selectedTemplateExistsAsPersonalOverride()
                        ? 'Update Personal'
                        : 'Save Personal',
                    loading:
                        _busy && _busyMessage == 'Saving personal override',
                    loadingLabel: 'Saving...',
                    textStyle: const TextStyle(
                      fontFamily: TraceFonts.spaceGrotesk,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                    spinnerColor: TraceColors.background,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _duplicateCurrentTemplate,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Duplicate'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _selectedTemplateExistsAsPersonalOverride()
                          ? _deleteSelectedPersonalOverride
                          : _deleteCurrentTemplate,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        side: const BorderSide(color: TraceColors.error),
                        foregroundColor: TraceColors.error,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: TraceLoadingButtonContent(
                        label: 'Delete',
                        loading:
                            _busy &&
                            _busyMessage == 'Deleting personal override',
                        loadingLabel: 'Deleting...',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWorkshopSection() {
    final example = _exampleController.text.trim();
    final currentTemplate = _currentTemplate();
    final currentInstitution = _currentInstitution();
    final groups = _testResult?.groups.entries.toList() ?? const [];
    final extractionRows = <MapEntry<String, String>>[
      if ((_testResult?.groups['account'] ?? '').trim().isNotEmpty)
        MapEntry('Account', _testResult!.groups['account']!.trim()),
      if (_testResult?.match != null)
        MapEntry('Amount', '${_testResult!.match!.amount}'),
      if ((_testResult?.groups['date'] ?? '').trim().isNotEmpty)
        MapEntry('Date', _testResult!.groups['date']!.trim()),
      if ((_testResult?.match?.merchantRaw ?? '').trim().isNotEmpty)
        MapEntry('Merchant', _testResult!.match!.merchantRaw.trim()),
      if ((_testResult?.groups['balance'] ?? '').trim().isNotEmpty)
        MapEntry('Balance', _testResult!.groups['balance']!.trim()),
    ];

    return Container(
      color: TraceColors.background,
      child: Column(
        children: [
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: TraceColors.border)),
                color: TraceColors.background,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: TraceColors.border),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Text(
                          'PATTERN EDITOR',
                          style: TextStyle(
                            fontFamily: TraceFonts.spaceGrotesk,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                            color: TraceColors.textMuted,
                          ),
                        ),
                        const Spacer(),
                        if (currentTemplate != null)
                          _CompactBadge(
                            label: ((currentTemplate['id'] as String?) ?? '')
                                .trim(),
                            mono: true,
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (currentInstitution != null) ...[
                          _CompactBadge(
                            label:
                                '${(currentInstitution['name'] as String?) ?? 'Institution'} • ${(((currentInstitution['templates'] as List?) ?? const []).length)} templates',
                            mono: true,
                          ),
                          const SizedBox(height: 12),
                        ],
                        _FieldLabel('Regex Pattern'),
                        const SizedBox(height: 8),
                        _EditorField(
                          controller: _patternController,
                          onChanged: (_) {
                            _updateCurrentTemplate();
                            _runLiveTest();
                          },
                          maxLines: 4,
                          mono: true,
                          compact: true,
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final placeholder in const [
                              '<amount>',
                              '<merchant>',
                              '<tag>',
                              '<date>',
                              '<ref>',
                            ])
                              _ChoicePill(
                                label: placeholder,
                                selected: false,
                                mono: true,
                                onTap: () => _insertPlaceholder(placeholder),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Container(
              color: TraceColors.background,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: TraceColors.border),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Text(
                          'LIVE TEST',
                          style: TextStyle(
                            fontFamily: TraceFonts.spaceGrotesk,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                            color: TraceColors.textMuted,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Real-time',
                          style: monoStyle(
                            size: 10,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                        ),
                        const Spacer(),
                        SizedBox(
                          height: 30,
                          child: FilledButton(
                            onPressed: _busy ? null : _runTest,
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              minimumSize: const Size(0, 30),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: TraceLoadingButtonContent(
                              label: 'Run',
                              loading: false,
                              loadingLabel: 'Running...',
                              textStyle: const TextStyle(fontSize: 12),
                              spinnerColor: TraceColors.background,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        _FieldLabel('Test SMS'),
                        const SizedBox(height: 8),
                        _EditorField(
                          controller: _testMessageController,
                          maxLines: 4,
                          mono: true,
                          compact: true,
                          onChanged: (_) => _runLiveTest(),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: example.isEmpty
                                    ? null
                                    : () {
                                        _testMessageController.text = example;
                                        _runLiveTest();
                                      },
                                child: const Text('Use Example'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  _testMessageController.clear();
                                  _runLiveTest();
                                },
                                child: const Text('Clear'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _FieldLabel('Extraction Results'),
                        const SizedBox(height: 8),
                        if (extractionRows.isEmpty)
                          const _EmptyCard(
                            message:
                                'Select a template and paste an SMS to see real-time extraction.',
                          )
                        else
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                for (var i = 0; i < extractionRows.length; i++)
                                  _WorkshopExtractionRow(
                                    label: extractionRows[i].key,
                                    value: extractionRows[i].value,
                                    isLast: i == extractionRows.length - 1,
                                  ),
                              ],
                            ),
                          ),
                        if (groups.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _FieldLabel('Captures'),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              border: Border.all(color: TraceColors.border),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (final entry in groups)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text(
                                      '${entry.key} = ${entry.value}',
                                      style: monoStyle(
                                        size: 11,
                                        color: TraceColors.textMuted,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: TraceColors.border)),
              color: TraceColors.background,
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _SectionLabel('TEST ANY SMS WITH ACTIVE PARSER'),
                  const SizedBox(height: 10),
                  _EditorField(
                    controller: _anySenderController,
                    compact: true,
                    mono: true,
                    hintText: 'Sender, e.g. VM-HDFCBK',
                  ),
                  const SizedBox(height: 8),
                  _EditorField(
                    controller: _anySmsController,
                    maxLines: 4,
                    compact: true,
                    mono: true,
                    hintText: 'Paste any SMS body here',
                  ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: _runAnySmsTest,
                    icon: const Icon(Icons.science_outlined),
                    label: const Text('Test Full Parser'),
                  ),
                  if (_anySmsResult != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: _anySmsResult!.status == SmsStatus.parsed
                              ? Theme.of(context).colorScheme.primary
                              : TraceColors.error,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Status: ${_anySmsResult!.status.name}\nStage: ${_anySmsResult!.stage}\nTemplate: ${_anySmsResult!.templateId.isEmpty ? '-' : _anySmsResult!.templateId}\nReason: ${_anySmsResult!.reason ?? '-'}\nMerchant: ${_anySmsResult!.transaction?.merchant ?? '-'}\nAmount: ${_anySmsResult!.transaction?.amount ?? '-'}\nCategory: ${_anySmsResult!.transaction?.category ?? '-'}',
                        style: monoStyle(
                          size: 11,
                          color: TraceColors.textMuted,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJsonSection(_ValidationSummary validation) {
    final isValid = validation.isClean;
    final templateStore = ref.watch(traceTemplateStoreProvider);
    final hasDraft = (HiveService.instance.getTemplateEditorDraftJson() ?? '')
        .trim()
        .isNotEmpty;
    final lines =
        (_rawJsonController.text.isEmpty
                ? _exportJson()
                : _rawJsonController.text)
            .split('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: TraceColors.border),
            color: TraceColors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionLabel('RAW JSON'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _CompactBadge(
                    label: hasDraft ? 'draft saved' : 'no draft',
                    mono: true,
                  ),
                  _CompactBadge(
                    label: 'source ${templateStore.sourceLabel}',
                    mono: true,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.primaryContainer.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Template Store Workflow',
                      style: TextStyle(
                        fontFamily: TraceFonts.spaceGrotesk,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: TraceColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Templates ship inside the app. Your changes stay in this draft workspace until you apply them.',
                      style: monoStyle(
                        size: 10,
                        color: TraceColors.textMuted,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                height: 420,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isValid ? TraceColors.border : TraceColors.error,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                clipBehavior: Clip.antiAlias,
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      color: TraceColors.surface,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        itemCount: lines.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8, bottom: 4),
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                '${index + 1}',
                                style: monoStyle(
                                  size: 11,
                                  color: TraceColors.border,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const VerticalDivider(width: 1, color: TraceColors.border),
                    Expanded(
                      child: Container(
                        color: const Color(0xFF0D0F0E),
                        child: TextField(
                          controller: _rawJsonController,
                          maxLines: null,
                          expands: true,
                          keyboardType: TextInputType.multiline,
                          cursorColor: Theme.of(context).colorScheme.primary,
                          style: monoStyle(
                            size: 12,
                            color: TraceColors.textPrimary,
                            height: 1.5,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.all(16),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (!validation.isClean) ...[
          const SizedBox(height: 12),
          _buildValidationSection(validation),
        ],
      ],
    );
  }

  Widget _buildValidationSection(_ValidationSummary validation) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: TraceColors.border),
        color: TraceColors.surface,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'VALIDATION',
            style: monoStyle(
              size: 12,
              color: TraceColors.textMuted,
              weight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          _ValidationRow(
            label: 'Duplicate institution ids',
            value: '${validation.duplicateInstitutionIds.length}',
          ),
          _ValidationRow(
            label: 'Duplicate template ids',
            value: '${validation.duplicateTemplateIds.length}',
          ),
          _ValidationRow(
            label: 'Pattern errors',
            value: '${validation.badPatterns.length}',
          ),
          const SizedBox(height: 8),
          if (validation.isClean)
            const Text(
              'No duplicate ids or regex compilation errors found.',
              style: TextStyle(
                fontFamily: TraceFonts.spaceGrotesk,
                fontSize: 12,
                color: TraceColors.textMuted,
              ),
            )
          else ...[
            if (validation.duplicateInstitutionIds.isNotEmpty) ...[
              _ValidationList(
                title: 'Duplicate institution ids',
                items: validation.duplicateInstitutionIds,
              ),
              const SizedBox(height: 8),
            ],
            if (validation.duplicateTemplateIds.isNotEmpty) ...[
              _ValidationList(
                title: 'Duplicate template ids',
                items: validation.duplicateTemplateIds,
              ),
              const SizedBox(height: 8),
            ],
            if (validation.badPatterns.isNotEmpty)
              _ValidationList(
                title: 'Pattern errors',
                items: validation.badPatterns
                    .map(
                      (issue) =>
                          '${issue.institutionId} / ${issue.templateId}: ${issue.error}',
                    )
                    .toList(),
              ),
          ],
        ],
      ),
    );
  }
}

class _ConsoleTopBar extends StatelessWidget {
  const _ConsoleTopBar({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: TraceColors.border)),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () {
              if (context.canPop()) {
                context.pop();
              }
            },
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                border: Border.all(color: TraceColors.border),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.chevron_left,
                color: TraceColors.textMuted,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Color(0xFF10B981),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: TraceFonts.spaceGrotesk,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
                color: TraceColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionChip extends StatelessWidget {
  const _SectionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: selected
            ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.16)
            : Colors.transparent,
        side: BorderSide(
          color: selected
              ? Theme.of(context).colorScheme.primary
              : TraceColors.border,
          width: selected ? 2 : 1,
        ),
      ),
      child: Text(
        label,
        style: monoStyle(
          size: 11,
          color: selected
              ? Theme.of(context).colorScheme.primary
              : TraceColors.textMuted,
          weight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        fontFamily: TraceFonts.spaceGrotesk,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
        color: TraceColors.textMuted,
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: monoStyle(
        size: 12,
        color: TraceColors.textMuted,
        weight: FontWeight.w500,
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.all(12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(icon, size: 18),
      ),
    );
  }
}

class _CompactBadge extends StatelessWidget {
  const _CompactBadge({required this.label, this.mono = false});

  final String label;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: TraceColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        softWrap: false,
        style: mono
            ? monoStyle(
                size: 10,
                color: TraceColors.textMuted,
                weight: FontWeight.w500,
              )
            : const TextStyle(
                fontFamily: TraceFonts.spaceGrotesk,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: TraceColors.textMuted,
              ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.label, this.color = TraceColors.border});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(border: Border.all(color: color)),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: monoStyle(
          size: 10,
          color: color == TraceColors.border ? TraceColors.textMuted : color,
          weight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.large = false,
    this.mono = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool large;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: selected
                ? Theme.of(context).colorScheme.primary
                : TraceColors.border,
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: selected
              ? Theme.of(
                  context,
                ).colorScheme.primaryContainer.withValues(alpha: 0.38)
              : Colors.transparent,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: large ? 16 : 12,
          vertical: large ? 14 : 10,
        ),
        child: Text(
          label,
          style: mono
              ? monoStyle(
                  size: 11,
                  color: selected
                      ? Theme.of(context).colorScheme.secondary
                      : Theme.of(context).colorScheme.secondary,
                )
              : const TextStyle(
                  fontFamily: TraceFonts.spaceGrotesk,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: TraceColors.textMuted,
                ).copyWith(
                  color: selected
                      ? Theme.of(context).colorScheme.secondary
                      : TraceColors.textMuted,
                ),
        ),
      ),
    );
  }
}

class _EditorField extends StatelessWidget {
  const _EditorField({
    required this.controller,
    this.onChanged,
    this.maxLines = 1,
    this.mono = false,
    this.hintText,
    this.compact = false,
  });

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final int maxLines;
  final bool mono;
  final String? hintText;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      maxLines: maxLines,
      style: mono
          ? monoStyle(size: 12, color: TraceColors.textPrimary, height: 1.5)
          : const TextStyle(
              fontFamily: TraceFonts.spaceGrotesk,
              fontSize: 14,
              color: TraceColors.textPrimary,
            ),
      decoration: InputDecoration(
        hintText: hintText,
        filled: compact,
        fillColor: compact ? const Color(0xFF0D0F0E) : null,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: TraceColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.primary,
            width: 2,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: TraceColors.border),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: compact ? 16 : 14,
          vertical: compact ? 16 : 14,
        ),
      ),
    );
  }
}

class _ChevronEditorField extends StatelessWidget {
  const _ChevronEditorField({
    required this.controller,
    this.onChanged,
    this.hintText,
  });

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final String? hintText;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: const TextStyle(
        fontFamily: TraceFonts.spaceGrotesk,
        fontSize: 14,
        color: TraceColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        filled: true,
        fillColor: const Color(0xFF0D0F0E),
        suffixIcon: const Icon(
          Icons.keyboard_arrow_down,
          color: TraceColors.textMuted,
          size: 18,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: TraceColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.primary,
            width: 2,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: TraceColors.border),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
    );
  }
}

class _WorkshopExtractionRow extends StatelessWidget {
  const _WorkshopExtractionRow({
    required this.label,
    required this.value,
    required this.isLast,
  });

  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
        border: Border(
          bottom: isLast
              ? BorderSide.none
              : const BorderSide(color: TraceColors.border),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: monoStyle(
                size: 11,
                color: Theme.of(context).colorScheme.secondary,
              ),
            ),
          ),
          Text(
            value,
            style: monoStyle(size: 11, color: TraceColors.textPrimary),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.check,
            size: 14,
            color: Theme.of(context).colorScheme.primary,
          ),
        ],
      ),
    );
  }
}

class _InstitutionCard extends StatelessWidget {
  const _InstitutionCard({
    required this.item,
    required this.expanded,
    required this.hideIgnoreTemplates,
    required this.selectedInstitutionIndex,
    required this.selectedTemplateIndex,
    required this.onSelectTemplate,
    required this.onToggleInstitution,
  });

  final _FilteredInstitution item;
  final bool expanded;
  final bool hideIgnoreTemplates;
  final int? selectedInstitutionIndex;
  final int? selectedTemplateIndex;
  final void Function(int institutionIndex, int templateIndex) onSelectTemplate;
  final ValueChanged<int> onToggleInstitution;

  @override
  Widget build(BuildContext context) {
    final institution = item.institution;
    final templates = (institution['templates'] as List? ?? const [])
        .map((template) => Map<String, dynamic>.from(template as Map))
        .toList();
    final visibleTemplates = _visibleTemplates(item, templates);

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: TraceColors.border),
        color: TraceColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            (institution['name'] as String?) ?? 'Institution',
                            style: const TextStyle(
                              fontFamily: TraceFonts.spaceGrotesk,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                              color: TraceColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            '${((institution['senders'] as List?) ?? const []).join(', ')} • ${visibleTemplates.length} tmpl',
                            overflow: TextOverflow.ellipsis,
                            style: monoStyle(
                              size: 11,
                              color: TraceColors.textMuted,
                              weight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => onToggleInstitution(item.index),
                    icon: Icon(
                      expanded
                          ? Icons.keyboard_arrow_down
                          : Icons.chevron_right,
                      color: TraceColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (expanded) ...[
              const SizedBox(height: 8),
              Column(
                children: [
                  for (var i = 0; i < visibleTemplates.length; i++) ...[
                    InkWell(
                      onTap: () => onSelectTemplate(
                        item.index,
                        (visibleTemplates[i]['__index'] as int?) ?? i,
                      ),
                      child: Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 0),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(
                              color: i == 0
                                  ? TraceColors.border
                                  : Colors.transparent,
                            ),
                            bottom: const BorderSide(color: TraceColors.border),
                          ),
                          color:
                              selectedInstitutionIndex == item.index &&
                                  selectedTemplateIndex ==
                                      ((visibleTemplates[i]['__index']
                                              as int?) ??
                                          i)
                              ? const Color(0x26059669)
                              : Colors.transparent,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              (visibleTemplates[i]['id'] as String?) ?? '',
                              style: monoStyle(
                                size: 11,
                                color: TraceColors.textPrimary,
                                weight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(6),
                                color: _intentChipBackground(
                                  context,
                                  ((visibleTemplates[i]['intent'] as String?) ??
                                          '')
                                      .toUpperCase(),
                                ),
                              ),
                              child: Text(
                                ((visibleTemplates[i]['intent'] as String?) ??
                                        '')
                                    .toUpperCase(),
                                style: monoStyle(
                                  size: 10,
                                  color: _intentChipForeground(
                                    context,
                                    ((visibleTemplates[i]['intent']
                                                as String?) ??
                                            '')
                                        .toUpperCase(),
                                  ),
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _patternPreview(
                                  (visibleTemplates[i]['pattern'] as String?) ??
                                      '',
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: monoStyle(
                                  size: 11,
                                  color: TraceColors.textMuted,
                                ),
                              ),
                            ),
                            if (selectedInstitutionIndex == item.index &&
                                selectedTemplateIndex ==
                                    ((visibleTemplates[i]['__index'] as int?) ??
                                        i)) ...[
                              const SizedBox(width: 8),
                              Container(
                                width: 3,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.primary,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _visibleTemplates(
    _FilteredInstitution item,
    List<Map<String, dynamic>> templates,
  ) {
    final filtered = <Map<String, dynamic>>[];
    for (var index = 0; index < templates.length; index++) {
      final template = {...templates[index], '__index': index};
      if (item.filteredTemplateIds == null ||
          item.filteredTemplateIds!.contains(
            (template['id'] as String?) ?? '',
          )) {
        filtered.add(template);
      }
    }
    final actionable = <Map<String, dynamic>>[];
    final ignored = <Map<String, dynamic>>[];
    for (final template in filtered) {
      final intent = ((template['intent'] as String?) ?? '')
          .trim()
          .toUpperCase();
      if (intent == 'IGNORE') {
        ignored.add(template);
      } else {
        actionable.add(template);
      }
    }
    return hideIgnoreTemplates ? actionable : [...actionable, ...ignored];
  }

  String _patternPreview(String pattern) {
    final trimmed = pattern.replaceAll('\n', ' ').trim();
    if (trimmed.length <= 56) return trimmed;
    return '${trimmed.substring(0, 56)}...';
  }
}

class _ValidationList extends StatelessWidget {
  const _ValidationList({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: monoStyle(
            size: 11,
            color: TraceColors.error,
            weight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              item,
              style: monoStyle(size: 11, color: TraceColors.textMuted),
            ),
          ),
      ],
    );
  }
}

class _ValidationRow extends StatelessWidget {
  const _ValidationRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: TraceFonts.spaceGrotesk,
                fontSize: 12,
                color: TraceColors.textMuted,
              ),
            ),
          ),
          Text(
            value,
            style: monoStyle(
              size: 12,
              color: TraceColors.textPrimary,
              weight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: TraceColors.border),
        color: TraceColors.surface,
      ),
      child: Text(
        message,
        style: const TextStyle(
          fontFamily: TraceFonts.spaceGrotesk,
          fontSize: 13,
          color: TraceColors.textMuted,
        ),
      ),
    );
  }
}

class _JsonSyntaxController extends TextEditingController {
  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final baseStyle =
        style ?? monoStyle(size: 12, color: TraceColors.textPrimary);
    final source = text;
    final spans = <TextSpan>[];
    var cursor = 0;

    final regex = RegExp(
      r'"[^"\\]*(?:\\.[^"\\]*)*"\s*:|"[^"\\]*(?:\\.[^"\\]*)*"|\b(?:true|false|null)\b|-?\d+(?:\.\d+)?|[{}\[\]]',
    );

    for (final match in regex.allMatches(source)) {
      if (match.start > cursor) {
        spans.add(
          TextSpan(
            text: source.substring(cursor, match.start),
            style: baseStyle,
          ),
        );
      }
      final token = match.group(0) ?? '';
      spans.add(
        TextSpan(
          text: token,
          style: baseStyle.copyWith(color: _jsonTokenColor(context, token)),
        ),
      );
      cursor = match.end;
    }
    if (cursor < source.length) {
      spans.add(TextSpan(text: source.substring(cursor), style: baseStyle));
    }
    return TextSpan(style: baseStyle, children: spans);
  }

  Color _jsonTokenColor(BuildContext context, String token) {
    if (token.endsWith(':')) {
      return Theme.of(context).colorScheme.primary;
    }
    if (token.startsWith('"')) {
      return Theme.of(context).colorScheme.secondary;
    }
    if (token == 'true' || token == 'false' || token == 'null') {
      return TraceColors.textPrimary;
    }
    if (RegExp(r'^-?\d+(?:\.\d+)?$').hasMatch(token)) {
      return TraceColors.textPrimary;
    }
    if ('{}[]'.contains(token)) {
      return TraceColors.textMuted;
    }
    return TraceColors.textPrimary;
  }
}

String _slugify(String value) {
  final slug = value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'_+'), '_')
      .replaceAll(RegExp(r'^_|_$'), '');
  return slug.isEmpty ? 'custom' : slug;
}

String _buildTemplateId(String senderFamily) {
  final slug = _slugify(senderFamily);
  return '${slug}_debit_${DateTime.now().millisecondsSinceEpoch}';
}

Color _intentChipBackground(BuildContext context, String intent) {
  return switch (intent) {
    'DEBIT' => Theme.of(context).colorScheme.primary.withValues(alpha: 0.18),
    'CREDIT' => Theme.of(context).colorScheme.secondary.withValues(alpha: 0.18),
    _ => TraceColors.border.withValues(alpha: 0.35),
  };
}

Color _intentChipForeground(BuildContext context, String intent) {
  return switch (intent) {
    'DEBIT' => Theme.of(context).colorScheme.primary,
    'CREDIT' => Theme.of(context).colorScheme.secondary,
    _ => TraceColors.textMuted,
  };
}

class _FilteredInstitution {
  const _FilteredInstitution({
    required this.institution,
    required this.index,
    this.filteredTemplateIds,
  });

  final Map<String, dynamic> institution;
  final int index;
  final Set<String>? filteredTemplateIds;
}

class _ValidationSummary {
  const _ValidationSummary({
    this.duplicateInstitutionIds = const [],
    this.duplicateTemplateIds = const [],
    this.badPatterns = const [],
  });

  final List<String> duplicateInstitutionIds;
  final List<String> duplicateTemplateIds;
  final List<_PatternIssue> badPatterns;

  bool get isClean =>
      duplicateInstitutionIds.isEmpty &&
      duplicateTemplateIds.isEmpty &&
      badPatterns.isEmpty;
}

class _PatternIssue {
  const _PatternIssue({
    required this.institutionId,
    required this.templateId,
    required this.error,
  });

  final String institutionId;
  final String templateId;
  final String error;
}
