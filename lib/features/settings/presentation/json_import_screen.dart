import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../ai/track_json_importer.dart';
import '../../../ai/track_prompt_builder.dart';
import '../../../app/theme/trace_theme.dart';
import '../../../core/feedback/trace_feedback.dart';
import '../../../core/widgets/trace_loading.dart';
import '../../../data/trace/trace_app_controller.dart';
import 'components/settings_top_bar.dart';

class JsonImportScreen extends ConsumerStatefulWidget {
  const JsonImportScreen({super.key});

  static const routePath = '/settings/json-import';

  @override
  ConsumerState<JsonImportScreen> createState() => _JsonImportScreenState();
}

class _JsonImportScreenState extends ConsumerState<JsonImportScreen> {
  final _controller = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(traceAppControllerProvider);
    final prompt = const TrackPromptBuilder().build(appState);
    return Scaffold(
      backgroundColor: TraceColors.background,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                const SettingsTopBar(title: 'Import AI JSON'),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    border: Border.all(color: TraceColors.border),
                    color: TraceColors.surface,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'LLM PROMPT',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: TraceColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Copy this prompt, paste it into any LLM with your SMS messages, then paste the returned JSON below. The LLM must use its own understanding; Track only imports the final JSON.',
                        style: monoStyle(
                          size: 11,
                          color: TraceColors.textMuted,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(text: prompt),
                            );
                            if (!context.mounted) return;
                            showTraceFeedback(
                              context,
                              message: 'AI instruction prompt copied',
                              kind: TraceFeedbackKind.success,
                            );
                          },
                          icon: const Icon(Icons.copy),
                          label: const Text('Copy AI Prompt'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _controller,
                  maxLines: 16,
                  style: monoStyle(size: 12, color: TraceColors.textPrimary),
                  decoration: const InputDecoration(
                    hintText: 'Paste AI JSON response here',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _busy ? null : _pickFile,
                        icon: const Icon(Icons.file_open_outlined),
                        label: const Text('Pick File'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _busy ? null : _import,
                        icon: const Icon(Icons.download_done_outlined),
                        label: const Text('Import'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            TraceLoadingOverlay(
              visible: _busy,
              label: 'Importing AI JSON',
              detail: 'Track is validating entries and updating the ledger.',
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickFile() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['json', 'txt'],
    );
    final path = file?.path;
    if (path == null) return;
    _controller.text = await File(path).readAsString();
  }

  Future<void> _import() async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      showTraceFeedback(
        context,
        message: 'Paste or pick JSON first',
        kind: TraceFeedbackKind.error,
      );
      return;
    }
    setState(() => _busy = true);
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
    } catch (error) {
      if (!mounted) return;
      showTraceFeedback(
        context,
        message: 'Could not import JSON: $error',
        kind: TraceFeedbackKind.error,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
