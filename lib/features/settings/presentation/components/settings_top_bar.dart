import 'package:flutter/material.dart';

import '../../../../app/theme/trace_theme.dart';

class SettingsTopBar extends StatelessWidget {
  const SettingsTopBar({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: TraceColors.border)),
      ),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: TraceColors.border),
            ),
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(
                Icons.chevron_left,
                color: TraceColors.textMuted,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(width: 8, height: 8, color: primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: TraceColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
