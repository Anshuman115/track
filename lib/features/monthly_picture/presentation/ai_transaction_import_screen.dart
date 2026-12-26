import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';

import '../../../ai/track_json_importer.dart';
import '../../../ai/track_ai_bundle.dart';
import '../../../ai/track_prompt_builder.dart';
import '../../../ai/track_sms_filter.dart';
import '../../../app/theme/trace_theme.dart';
import '../../../core/feedback/trace_feedback.dart';
import '../../../core/widgets/trace_loading.dart';
import '../../../data/trace/trace_app_controller.dart';
import '../../../kotlin_bridge/android_sms_bridge.dart';
import '../../settings/presentation/components/settings_top_bar.dart';

class AiTransactionImportScreen extends ConsumerStatefulWidget {
  const AiTransactionImportScreen({super.key});

  static const routePath = '/home/add-transactions';

  @override
  ConsumerState<AiTransactionImportScreen> createState() =>
      _AiTransactionImportScreenState();
}

class _AiTransactionImportScreenState
    extends ConsumerState<AiTransactionImportScreen> {
  static const _clipboardSafeBytes = 350 * 1024;

  final _jsonController = TextEditingController();
  _ImportRange _range = _ImportRange.sixMonths;
  DateTime? _customFrom;
  DateTime? _customTo;
  List<Map<String, dynamic>> _sms = const [];
  String _prompt = '';
  String? _bundleFilePath;
  String? _jsonFilePath;
  String? _jsonFileName;
  int _promptBytes = 0;
  bool _promptCopiedToClipboard = false;
  bool _busy = false;
  String _busyLabel = '';
  int _step = 0;

  @override
  void initState() {
    super.initState();
    final appState = ref.read(traceAppControllerProvider);
    _range = appState.transactions.isEmpty
        ? _ImportRange.sixMonths
        : _ImportRange.sinceLastTransaction;
  }

  @override
  void dispose() {
    _jsonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(traceAppControllerProvider);
    final isFirstImport = appState.transactions.isEmpty;

    return Scaffold(
      backgroundColor: TraceColors.background,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                const SettingsTopBar(title: 'ADD TRANSACTIONS'),
                const SizedBox(height: 12),
                _StepHeader(step: _step),
                const SizedBox(height: 12),
                if (_step == 0)
                  _buildPromptStep(context, isFirstImport)
                else
                  _buildImportStep(context),
              ],
            ),
            TraceLoadingOverlay(
              visible: _busy,
              label: _busyLabel,
              detail:
                  'Track is preparing the SMS bundle and instruction prompt.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromptStep(BuildContext context, bool isFirstImport) {
    final palette = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Panel(
          title: isFirstImport ? 'First Import Range' : 'SMS Range',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isFirstImport
                    ? 'Choose how much history to include. Custom range is available.'
                    : 'Default is from your latest ledger transaction to today. You can override it.',
                style: monoStyle(
                  size: 12,
                  color: TraceColors.textMuted,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (!isFirstImport)
                    _RangeChip(
                      label: 'Since Last Txn',
                      selected: _range == _ImportRange.sinceLastTransaction,
                      onTap: () => setState(
                        () => _range = _ImportRange.sinceLastTransaction,
                      ),
                    ),
                  for (final option in _ImportRange.historyOptions)
                    _RangeChip(
                      label: option.label,
                      selected: _range == option,
                      onTap: () => setState(() => _range = option),
                    ),
                  _RangeChip(
                    label: 'Custom',
                    selected: _range == _ImportRange.custom,
                    onTap: () => setState(() => _range = _ImportRange.custom),
                  ),
                ],
              ),
              if (_range == _ImportRange.custom) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _DateButton(
                        label: 'From',
                        value: _customFrom,
                        onTap: () async {
                          final picked = await _pickDate(_customFrom);
                          if (picked != null) {
                            setState(() => _customFrom = picked);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _DateButton(
                        label: 'To',
                        value: _customTo,
                        onTap: () async {
                          final picked = await _pickDate(_customTo);
                          if (picked != null) {
                            setState(() => _customTo = picked);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Panel(
          title: 'Copy for an AI chat',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Track copies the bank SMS in this range together with a prompt. OTPs, personal numbers and messages without an amount are left out. You paste it into an AI chat yourself, so that service will see these messages.',
                style: monoStyle(
                  size: 12,
                  color: TraceColors.textMuted,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _busy ? null : _fetchAndCopyPrompt,
                  icon: const Icon(Icons.copy_all_outlined),
                  label: const Text('Copy SMS + AI Prompt'),
                ),
              ),
              if (_sms.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: palette.primary),
                    color: palette.primaryContainer,
                  ),
                  child: Text(
                    _bundleStatusText(),
                    style: monoStyle(
                      size: 12,
                      color: TraceColors.textPrimary,
                      height: 1.45,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _bundleFilePath == null || _busy
                        ? null
                        : _sharePromptFile,
                    icon: const Icon(Icons.ios_share_outlined),
                    label: const Text('Share AI Bundle'),
                  ),
                ),
                if (_prompt.isNotEmpty &&
                    _promptBytes <= _clipboardSafeBytes) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : _copyPromptAgain,
                      icon: const Icon(Icons.copy),
                      label: const Text('Copy Again'),
                    ),
                  ),
                ],
              ],
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _sms.isEmpty
                      ? null
                      : () => setState(() => _step = 1),
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('Next: Import JSON'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildImportStep(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Panel(
          title: 'Import AI JSON',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Paste the JSON the AI returned, or pick a JSON/TXT file if the response is too large. Track will add transactions, skip duplicates, and keep original SMS audit rows.',
                style: monoStyle(
                  size: 12,
                  color: TraceColors.textMuted,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _jsonController,
                maxLines: 16,
                style: monoStyle(size: 12, color: TraceColors.textPrimary),
                decoration: const InputDecoration(
                  hintText: '{"transactions":[...]}',
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : _pickJsonFile,
                  icon: const Icon(Icons.file_open_outlined),
                  label: const Text('Pick JSON File'),
                ),
              ),
              if (_jsonFileName != null) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: TraceColors.border),
                    color: TraceColors.surface,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.description_outlined, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Selected: $_jsonFileName',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: monoStyle(
                            size: 12,
                            color: TraceColors.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _busy
                            ? null
                            : () => setState(() {
                                _jsonFilePath = null;
                                _jsonFileName = null;
                              }),
                        icon: const Icon(Icons.close),
                        tooltip: 'Remove file',
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : () => setState(() => _step = 0),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Back'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _busy ? null : _importJson,
                      icon: const Icon(Icons.download_done_outlined),
                      label: const Text('Done Import'),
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

  Future<void> _fetchAndCopyPrompt() async {
    final range = _resolveRange();
    if (_range == _ImportRange.custom && range.from == null) {
      showTraceFeedback(
        context,
        message: 'Choose a custom start date first',
        kind: TraceFeedbackKind.error,
      );
      return;
    }

    setState(() {
      _busy = true;
      _busyLabel = 'Fetching SMS';
    });
    try {
      final status = await Permission.sms.request();
      if (!status.isGranted && !status.isLimited && !status.isProvisional) {
        if (!mounted) return;
        showTraceFeedback(
          context,
          message: 'SMS permission is needed to prepare this prompt',
          kind: TraceFeedbackKind.error,
        );
        return;
      }

      final messages = const TrackSmsFilter().filter(
        await AndroidSmsBridge.fetchSmsForAiImport(
          from: range.from,
          to: range.to,
        ),
      );
      if (!mounted) return;
      if (messages.isEmpty) {
        showTraceFeedback(
          context,
          message: 'No bank SMS found for selected range',
          kind: TraceFeedbackKind.info,
        );
        return;
      }

      final appState = ref.read(traceAppControllerProvider);
      final prompt = const TrackPromptBuilder().build(appState, sms: messages);
      final promptBytes = utf8.encode(prompt).length;
      final bundleFilePath = await writeAiBundle(prompt);
      final copiedToClipboard = await _copyPromptIfSafe(prompt, promptBytes);
      if (!mounted) return;
      setState(() {
        _sms = messages;
        _prompt = prompt;
        _promptBytes = promptBytes;
        _bundleFilePath = bundleFilePath;
        _promptCopiedToClipboard = copiedToClipboard;
        _step = copiedToClipboard ? 1 : 0;
      });
      showTraceFeedback(
        context,
        message: copiedToClipboard
            ? 'Copied AI prompt with ${messages.length} SMS'
            : 'Bundle is too large for clipboard. Use Share AI Bundle.',
        kind: TraceFeedbackKind.success,
      );
    } catch (error) {
      if (!mounted) return;
      showTraceFeedback(
        context,
        message: 'Could not prepare prompt: $error',
        kind: TraceFeedbackKind.error,
      );
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _busyLabel = '';
        });
      }
    }
  }

  String _bundleStatusText() {
    final size = _formatBytes(_promptBytes);
    if (_promptCopiedToClipboard) {
      return 'Copied ${_sms.length} SMS messages with the prompt ($size). A text file to share is also ready.';
    }
    return 'Prepared ${_sms.length} SMS messages with the prompt ($size). It is too large for the clipboard, so use Share AI Bundle and send the text file.';
  }

  Future<bool> _copyPromptIfSafe(String prompt, int promptBytes) async {
    if (promptBytes > _clipboardSafeBytes) return false;
    await Clipboard.setData(ClipboardData(text: prompt));
    return true;
  }

  Future<void> _copyPromptAgain() async {
    await Clipboard.setData(ClipboardData(text: _prompt));
    if (!mounted) return;
    setState(() => _promptCopiedToClipboard = true);
    showTraceFeedback(
      context,
      message: 'Prompt copied again',
      kind: TraceFeedbackKind.success,
    );
  }

  Future<void> _sharePromptFile() async {
    final path = _bundleFilePath;
    if (path == null) return;
    await SharePlus.instance.share(
      ShareParams(
        title: 'Track AI SMS Bundle',
        subject: 'Track AI SMS Bundle',
        text: 'Track AI SMS bundle. Upload or paste this file into an AI chat.',
        files: [XFile(path, mimeType: 'text/plain')],
        fileNameOverrides: ['track_ai_sms_bundle.txt'],
      ),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 KB';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).ceil()} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> _importJson() async {
    final text = await _readImportJson();
    if (!mounted) return;
    if (text.isEmpty) {
      showTraceFeedback(
        context,
        message: 'Paste AI JSON or pick a JSON file first',
        kind: TraceFeedbackKind.error,
      );
      return;
    }

    setState(() {
      _busy = true;
      _busyLabel = 'Importing transactions';
    });
    try {
      final appState = ref.read(traceAppControllerProvider);
      final result = const TrackJsonImporter().importJson(
        jsonString: text,
        state: appState,
      );
      ref
          .read(traceAppControllerProvider.notifier)
          .addTransactionsWithRawSms(
            incoming: result.transactions,
            rawSmsEntries: result.rawSms,
          );
      if (!mounted) return;
      showTraceFeedback(
        context,
        message:
            '${result.added} added, ${result.skippedDuplicates} duplicates, ${result.skippedIgnored} ignored, ${result.errors.length} errors',
        kind: result.hasErrors
            ? TraceFeedbackKind.info
            : TraceFeedbackKind.success,
      );
      if (!result.hasErrors) {
        await deleteAiBundles();
        if (!mounted) return;
        context.pop();
      }
    } catch (error) {
      if (!mounted) return;
      showTraceFeedback(
        context,
        message: 'Could not import JSON: $error',
        kind: TraceFeedbackKind.error,
      );
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _busyLabel = '';
        });
      }
    }
  }

  Future<void> _pickJsonFile() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['json', 'txt'],
    );
    final path = file?.path;
    if (file == null || path == null) return;
    setState(() {
      _jsonFilePath = path;
      _jsonFileName = file.name;
    });
    if (!mounted) return;
    showTraceFeedback(
      context,
      message: 'JSON file selected',
      kind: TraceFeedbackKind.success,
    );
  }

  Future<String> _readImportJson() async {
    final path = _jsonFilePath;
    if (path != null) {
      return File(path).readAsString();
    }
    return _jsonController.text.trim();
  }

  _ResolvedRange _resolveRange() {
    final now = DateTime.now();
    final appState = ref.read(traceAppControllerProvider);
    final latestTransaction = appState.transactions.isEmpty
        ? null
        : appState.transactions
              .reduce((a, b) => a.dateTime.isAfter(b.dateTime) ? a : b)
              .dateTime;

    final from = switch (_range) {
      _ImportRange.sinceLastTransaction => latestTransaction,
      _ImportRange.oneMonth => DateTime(now.year, now.month - 1, now.day),
      _ImportRange.threeMonths => DateTime(now.year, now.month - 3, now.day),
      _ImportRange.sixMonths => DateTime(now.year, now.month - 6, now.day),
      _ImportRange.twelveMonths => DateTime(now.year - 1, now.month, now.day),
      _ImportRange.allTime => null,
      _ImportRange.custom => _customFrom,
    };
    final to = _range == _ImportRange.custom
        ? _endOfDay(_customTo ?? now)
        : now;
    return _ResolvedRange(from: from, to: to);
  }

  Future<DateTime?> _pickDate(DateTime? initial) {
    final now = DateTime.now();
    return showDatePicker(
      context: context,
      initialDate: initial ?? now,
      firstDate: DateTime(now.year - 10),
      lastDate: now,
    );
  }
}

class _StepHeader extends StatelessWidget {
  const _StepHeader({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).colorScheme;
    return Row(
      children: [
        _StepPill(label: '1 COPY PROMPT', active: step == 0),
        Expanded(child: Divider(color: palette.primary, thickness: 1)),
        _StepPill(label: '2 IMPORT JSON', active: step == 1),
      ],
    );
  }
}

class _StepPill extends StatelessWidget {
  const _StepPill({required this.label, required this.active});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(
          color: active ? palette.primary : TraceColors.border,
        ),
        color: active ? palette.primaryContainer : TraceColors.surface,
      ),
      child: Text(
        label,
        style: monoStyle(
          size: 11,
          color: active ? TraceColors.textPrimary : TraceColors.textMuted,
          weight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: TraceColors.border),
        color: TraceColors.surface,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: TraceColors.textMuted),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _RangeChip extends StatelessWidget {
  const _RangeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(
            color: selected ? palette.primary : TraceColors.border,
            width: selected ? 2 : 1,
          ),
          color: selected ? palette.primaryContainer : Colors.transparent,
        ),
        child: Text(
          label,
          style: monoStyle(
            size: 12,
            color: selected ? TraceColors.textPrimary : TraceColors.textMuted,
            weight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _DateButton extends StatelessWidget {
  const _DateButton({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: const Icon(Icons.calendar_today_outlined, size: 16),
      label: Text(value == null ? label : _dateLabel(value!)),
    );
  }
}

enum _ImportRange {
  sinceLastTransaction('Since Last Txn'),
  oneMonth('1M'),
  threeMonths('3M'),
  sixMonths('6M'),
  twelveMonths('12M'),
  allTime('All'),
  custom('Custom');

  const _ImportRange(this.label);

  final String label;

  static const historyOptions = <_ImportRange>[
    oneMonth,
    threeMonths,
    sixMonths,
    twelveMonths,
    allTime,
  ];
}

class _ResolvedRange {
  const _ResolvedRange({required this.from, required this.to});

  final DateTime? from;
  final DateTime? to;
}

DateTime _endOfDay(DateTime value) {
  return DateTime(value.year, value.month, value.day, 23, 59, 59, 999);
}

String _dateLabel(DateTime value) {
  return '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
}
