import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/trace_theme.dart';
import '../../../data/hive/hive_service.dart';
import 'components/settings_top_bar.dart';
import 'single_sms_screen.dart';

class SmsAuditLogScreen extends ConsumerStatefulWidget {
  const SmsAuditLogScreen({super.key});

  static const routePath = '/settings/audit';

  @override
  ConsumerState<SmsAuditLogScreen> createState() => _SmsAuditLogScreenState();
}

class _SmsAuditLogScreenState extends ConsumerState<SmsAuditLogScreen> {
  String _filter = 'All';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final sms = HiveService.instance.getMessageAuditTrail().where((entry) {
      final matchesQuery =
          _query.isEmpty ||
          (entry['sender'] as String? ?? '').toLowerCase().contains(
            _query.toLowerCase(),
          ) ||
          (entry['body'] as String? ?? '').toLowerCase().contains(
            _query.toLowerCase(),
          );
      if (_filter == 'All') return matchesQuery;
      final matchesStatus =
          (entry['status'] as String? ?? '').toLowerCase() ==
          _filter.toLowerCase();
      return matchesStatus && matchesQuery;
    }).toList();
    final palette = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: TraceColors.background,
      body: SafeArea(
        child: Column(
          children: [
            SettingsTopBar(title: 'SMS AUDIT LOG'),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: TextField(
                onChanged: (value) => setState(() => _query = value),
                decoration: const InputDecoration(
                  hintText: 'Search sender or content',
                  prefixIcon: Icon(Icons.search, color: TraceColors.textMuted),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: ['All', 'Parsed', 'Ignored', 'Unrecognized', 'Failed']
                    .map(
                      (chip) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => setState(() => _filter = chip),
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: _filter == chip
                                    ? palette.primary
                                    : TraceColors.border,
                              ),
                              color: _filter == chip
                                  ? palette.primaryContainer
                                  : Colors.transparent,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            child: Text(
                              chip.toUpperCase(),
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: _filter == chip
                                        ? TraceColors.textPrimary
                                        : TraceColors.textMuted,
                                    fontSize: 10,
                                  ),
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  Container(
                    color: TraceColors.surface,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Text(
                      'MESSAGE AUDIT',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: TraceColors.textMuted,
                      ),
                    ),
                  ),
                  ...sms.map(
                    (item) => InkWell(
                      onTap: () => context.push(
                        '${SingleSmsScreen.routeBase}/${item['id']}',
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 3,
                            height: 86,
                            color: _statusColor(
                              item['status'] as String? ?? 'failed',
                              palette,
                            ),
                          ),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              decoration: const BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(color: TraceColors.border),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item['sender'] as String? ??
                                              'unknown',
                                          style: monoStyle(
                                            size: 12,
                                            color: palette.secondary,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        item['time_label'] as String? ?? '--',
                                        style: monoStyle(
                                          size: 10,
                                          color: TraceColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item['snippet'] as String? ?? '',
                                    style: const TextStyle(
                                      fontFamily: TraceFonts.spaceGrotesk,
                                      fontSize: 12,
                                      color: TraceColors.textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      _StatusPill(
                                        status:
                                            item['status'] as String? ??
                                            'failed',
                                      ),
                                      if ((item['template_id'] as String? ?? '')
                                          .isNotEmpty) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: TraceColors.border,
                                            ),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          child: Text(
                                            item['template_id'] as String,
                                            style: monoStyle(
                                              size: 9,
                                              color: TraceColors.textMuted,
                                            ),
                                          ),
                                        ),
                                      ],
                                      if ((item['stage'] as String? ?? '')
                                          .isNotEmpty) ...[
                                        const SizedBox(width: 8),
                                        Text(
                                          'Stage: ${item['stage']}',
                                          style: monoStyle(
                                            size: 9,
                                            color: TraceColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String status, ColorScheme palette) {
    switch (status) {
      case 'parsed':
        return palette.primary;
      case 'ignored':
        return TraceColors.border;
      case 'unrecognized':
        return palette.secondary;
      case 'failed':
      default:
        return TraceColors.error;
    }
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
