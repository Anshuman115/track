import 'package:flutter/material.dart';

import '../../app/theme/trace_theme.dart';

enum TraceFeedbackKind { success, info, error, undo }

void showTraceFeedback(
  BuildContext context, {
  required String message,
  TraceFeedbackKind kind = TraceFeedbackKind.info,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final snackBar = SnackBar(
    backgroundColor: switch (kind) {
      TraceFeedbackKind.success => const Color(0xFF0F2C22),
      TraceFeedbackKind.info => TraceColors.surface,
      TraceFeedbackKind.error => const Color(0xFF4A1717),
      TraceFeedbackKind.undo => const Color(0xFF232A34),
    },
    behavior: SnackBarBehavior.floating,
    content: Text(
      message,
      style: const TextStyle(
        fontFamily: TraceFonts.spaceGrotesk,
        color: TraceColors.textPrimary,
      ),
    ),
    action: actionLabel == null || onAction == null
        ? null
        : SnackBarAction(
            label: actionLabel,
            textColor: Colors.white,
            onPressed: onAction,
          ),
  );

  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(snackBar);
}
