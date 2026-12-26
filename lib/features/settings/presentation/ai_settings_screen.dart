import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../ai/track_parse_mode.dart';
import '../../../ai/track_prompt_builder.dart';
import '../../../app/theme/trace_theme.dart';
import '../../../data/trace/trace_app_controller.dart';
import 'components/settings_top_bar.dart';

class AiSettingsScreen extends ConsumerWidget {
  const AiSettingsScreen({super.key});

  static const routePath = '/settings/ai';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(trackParseModeProvider);
    final appState = ref.watch(traceAppControllerProvider);
    final prompt = const TrackPromptBuilder().build(appState);

    return Scaffold(
      backgroundColor: TraceColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            const SettingsTopBar(title: 'PARSING MODE'),
            const SizedBox(height: 12),
            _Card(
              title: 'How new SMS are read',
              child: RadioGroup<TrackParseMode>(
                groupValue: mode,
                onChanged: (value) {
                  if (value == null) return;
                  ref.read(trackParseModeProvider.notifier).setMode(value);
                },
                child: Column(
                  children: [
                    for (final option in TrackParseMode.values)
                      RadioListTile<TrackParseMode>(
                        value: option,
                        activeColor: Theme.of(context).colorScheme.primary,
                        title: Text(option.label),
                        subtitle: Text(option.description),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            _Card(
              title: 'Prompt Preview',
              child: SelectableText(
                prompt,
                style: monoStyle(size: 11, color: TraceColors.textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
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
