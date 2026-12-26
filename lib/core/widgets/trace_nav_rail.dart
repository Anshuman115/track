import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/trace_theme.dart';
import '../../features/correction_queue/presentation/correction_queue_screen.dart';
import '../../features/ledger/presentation/ledger_screen.dart';
import '../../features/monthly_picture/presentation/monthly_picture_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';

enum TraceDestination { monthly, ledger, corrections, settings }

class TraceNavRail extends StatelessWidget {
  const TraceNavRail({super.key, required this.current, required this.accent});

  final TraceDestination current;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _NavButton(
          icon: Icons.dashboard_outlined,
          active: current == TraceDestination.monthly,
          accent: accent,
          onTap: () => context.go(MonthlyPictureScreen.routePath),
        ),
        _NavButton(
          icon: Icons.menu_book_outlined,
          active: current == TraceDestination.ledger,
          accent: accent,
          onTap: () => context.go(LedgerScreen.routePath),
        ),
        _NavButton(
          icon: Icons.warning_amber_rounded,
          active: current == TraceDestination.corrections,
          accent: accent,
          onTap: () => context.go(CorrectionQueueScreen.routePath),
        ),
        _NavButton(
          icon: Icons.settings_outlined,
          active: current == TraceDestination.settings,
          accent: accent,
          onTap: () => context.go(SettingsScreen.routePath),
        ),
      ],
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.icon,
    required this.active,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final bool active;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: active ? accent : TraceColors.surface,
          border: Border.all(color: TraceColors.border),
        ),
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: 18,
          color: active ? TraceColors.background : TraceColors.textMuted,
        ),
      ),
    );
  }
}
