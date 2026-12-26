import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/trace_theme.dart';
import '../../onboarding/application/user_profile_controller.dart';
import '../../onboarding/domain/user_profile.dart';
import 'components/settings_top_bar.dart';

class AccentColorScreen extends ConsumerWidget {
  const AccentColorScreen({super.key});

  static const routePath = '/settings/accent';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(
      userProfileControllerProvider.select((profile) => profile.accentColor),
    );

    return Scaffold(
      backgroundColor: TraceColors.background,
      body: SafeArea(
        child: ListView(
          children: [
            const SettingsTopBar(title: 'ACCENT COLOR'),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
              child: Text(
                'CHOOSE YOUR ACCENT',
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: TraceColors.textMuted),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: TraceAccent.values.map((accent) {
                  final palette = accent.palette;
                  final isSelected = accent == selected;
                  return GestureDetector(
                    onTap: () => ref
                        .read(userProfileControllerProvider.notifier)
                        .updateAccentColor(accent),
                    child: SizedBox(
                      width: (MediaQuery.of(context).size.width - 32 - 60) / 4,
                      child: Column(
                        children: [
                          Container(
                            height: 68,
                            decoration: BoxDecoration(
                              color: palette.primary,
                              border: Border.all(
                                color: isSelected
                                    ? TraceColors.textPrimary
                                    : Colors.transparent,
                                width: 3,
                              ),
                            ),
                            child: isSelected
                                ? const Center(
                                    child: Icon(
                                      Icons.check,
                                      color: TraceColors.background,
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            accent.name.toUpperCase(),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: isSelected
                                      ? palette.light
                                      : TraceColors.border,
                                  fontSize: 8,
                                ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
              child: Text(
                'PREVIEW - MONTHLY PICTURE',
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: TraceColors.textMuted),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: TraceColors.border),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TOTAL SPENT',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: TraceColors.textMuted,
                        fontSize: 8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          '₹',
                          style: monoStyle(
                            size: 20,
                            color: selected.palette.primary,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '21,330',
                          style: monoStyle(
                            size: 28,
                            color: selected.palette.primary,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    for (final bar in const [
                      ('Food', 1.0),
                      ('Shopping', 0.7),
                      ('Transport', 0.5),
                      ('Bills', 0.3),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 64,
                              child: Text(
                                bar.$1,
                                style: const TextStyle(
                                  fontFamily: TraceFonts.spaceGrotesk,
                                  fontSize: 10,
                                  color: TraceColors.textMuted,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Stack(
                                children: [
                                  Container(
                                    height: 8,
                                    color: TraceColors.surface,
                                  ),
                                  FractionallySizedBox(
                                    widthFactor: bar.$2,
                                    child: Container(
                                      height: 8,
                                      color: selected.palette.primary
                                          .withValues(alpha: bar.$2),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
