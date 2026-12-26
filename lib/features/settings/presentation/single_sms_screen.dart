import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/trace_theme.dart';
import '../../../core/feedback/trace_feedback.dart';
import '../../../data/hive/hive_service.dart';
import '../../../data/trace/trace_app_controller.dart';
import 'raw_template_json_editor_screen.dart';
import 'components/settings_top_bar.dart';

class SingleSmsScreen extends ConsumerWidget {
  const SingleSmsScreen({super.key, required this.smsId});

  static const routeBase = '/settings/audit/message';

  final String smsId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sms = HiveService.instance
        .getMessageAuditTrail()
        .where((entry) => entry['id'] == smsId)
        .firstOrNull;
    if (sms == null) {
      return const Scaffold(
        backgroundColor: TraceColors.background,
        body: SafeArea(
          child: Center(
            child: Text(
              'SMS not found',
              style: TextStyle(
                fontFamily: TraceFonts.spaceGrotesk,
                color: TraceColors.textPrimary,
              ),
            ),
          ),
        ),
      );
    }

    final palette = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: TraceColors.background,
      body: SafeArea(
        child: ListView(
          children: [
            SettingsTopBar(title: 'SMS DETAIL'),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                children: [
                  _StatusPill(status: sms['status'] as String? ?? 'failed'),
                  const Spacer(),
                  Text(
                    sms['time_label'] as String? ?? '--',
                    style: monoStyle(size: 11, color: TraceColors.textMuted),
                  ),
                ],
              ),
            ),
            _SmsSection(
              title: 'RAW SMS BODY',
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: TraceColors.surface,
                  border: Border.all(color: TraceColors.border, width: 2),
                ),
                padding: const EdgeInsets.all(12),
                child: Text(
                  sms['body'] as String? ?? '',
                  style: monoStyle(
                    size: 12,
                    color: TraceColors.textPrimary,
                    height: 1.5,
                  ),
                ),
              ),
            ),
            _SmsSection(
              title: 'MATCHED TEMPLATE',
              child: Column(
                children: [
                  _SmsKeyValue(
                    label: 'Template ID',
                    value: (sms['template_id'] as String? ?? '').isEmpty
                        ? 'UNMATCHED'
                        : sms['template_id'] as String,
                    accent: palette.secondary,
                  ),
                  _SmsKeyValue(
                    label: 'Sender',
                    value: sms['sender'] as String? ?? '',
                    accent: palette.secondary,
                  ),
                  _SmsKeyValue(
                    label: 'Stage',
                    value: (sms['stage'] as String? ?? '').isEmpty
                        ? 'SAVED'
                        : sms['stage'] as String,
                    accent: palette.secondary,
                  ),
                  _SmsKeyValue(
                    label: 'Linked Tx',
                    value:
                        (sms['linked_transaction_id'] as String? ?? '').isEmpty
                        ? '-'
                        : sms['linked_transaction_id'] as String,
                    accent: palette.secondary,
                    isLast: true,
                  ),
                ],
              ),
            ),
            _SmsSection(
              title: 'EXTRACTED FIELDS',
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: palette.primary, width: 2),
                  color: palette.primaryContainer,
                ),
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    _SmsKeyValue(
                      label: 'status',
                      value: sms['status'] as String? ?? 'failed',
                      accent: palette.secondary,
                    ),
                    _SmsKeyValue(
                      label: 'sender',
                      value: sms['sender'] as String? ?? '',
                      accent: palette.secondary,
                    ),
                    _SmsKeyValue(
                      label: 'template',
                      value: (sms['template_id'] as String? ?? '').isEmpty
                          ? 'none'
                          : sms['template_id'] as String,
                      accent: palette.secondary,
                      isLast: true,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        final smsRecord = ref
                            .read(traceAppControllerProvider)
                            .rawSms
                            .where((entry) => entry.id == smsId)
                            .firstOrNull;
                        if (smsRecord == null) return;
                        context.push(
                          RawTemplateJsonEditorScreen.routePath,
                          extra: RawTemplateConsoleLaunchData(
                            seedSms: smsRecord,
                            sectionIndex: 1,
                          ),
                        );
                      },
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit Template'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        final smsRecord = ref
                            .read(traceAppControllerProvider)
                            .rawSms
                            .where((entry) => entry.id == smsId)
                            .firstOrNull;
                        if (smsRecord == null) return;
                        ref
                            .read(traceAppControllerProvider.notifier)
                            .rerunSms(smsRecord.id);
                        showTraceFeedback(
                          context,
                          message: 'Message reprocessed with current templates',
                          kind: TraceFeedbackKind.success,
                        );
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Re-run'),
                    ),
                  ),
                ],
              ),
            ),
            if ((sms['status'] as String? ?? '') == 'failed') ...[
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: Text(
                  'Processing stopped during extraction. Adjust the matching template or use raw JSON editing if the message format is unusual.',
                  style: TextStyle(
                    fontFamily: TraceFonts.spaceGrotesk,
                    color: TraceColors.textMuted,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SmsSection extends StatelessWidget {
  const _SmsSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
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

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).colorScheme;
    final color = switch (status) {
      'parsed' => palette.primary,
      'unrecognized' => palette.secondary,
      'failed' => TraceColors.error,
      'ignored' => TraceColors.textMuted,
      _ => TraceColors.textMuted,
    };

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 2),
        color: status == 'parsed'
            ? palette.primaryContainer
            : Colors.transparent,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      child: Text(
        status.toUpperCase(),
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: color, fontSize: 8),
      ),
    );
  }
}

class _SmsKeyValue extends StatelessWidget {
  const _SmsKeyValue({
    required this.label,
    required this.value,
    required this.accent,
    this.isLast = false,
  });

  final String label;
  final String value;
  final Color accent;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: TraceColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: monoStyle(size: 12, color: accent)),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: monoStyle(size: 12, color: TraceColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

extension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
