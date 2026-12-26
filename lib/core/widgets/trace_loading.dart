import 'package:flutter/material.dart';

import '../../app/theme/trace_theme.dart';

class TraceLoadingOverlay extends StatelessWidget {
  const TraceLoadingOverlay({
    super.key,
    required this.visible,
    required this.label,
    this.detail,
  });

  final bool visible;
  final String label;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        ignoring: !visible,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 160),
          opacity: visible ? 1 : 0,
          child: ColoredBox(
            color: Colors.black.withValues(alpha: 0.36),
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 320),
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: TraceColors.surface,
                  border: Border.all(color: TraceColors.border, width: 2),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 16,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.4),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: TraceFonts.spaceGrotesk,
                        fontWeight: FontWeight.w700,
                        color: TraceColors.textPrimary,
                        fontSize: 14,
                        letterSpacing: 0.4,
                      ),
                    ),
                    if ((detail ?? '').trim().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        detail!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: TraceFonts.spaceGrotesk,
                          color: TraceColors.textMuted,
                          fontSize: 12,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TraceInlineLoader extends StatelessWidget {
  const TraceInlineLoader({
    super.key,
    required this.label,
    this.detail,
    this.padding = const EdgeInsets.all(16),
  });

  final String label;
  final String? detail;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        border: Border.all(color: TraceColors.border),
        color: TraceColors.surface,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2.2),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: TraceFonts.spaceGrotesk,
                    fontWeight: FontWeight.w700,
                    color: TraceColors.textPrimary,
                    fontSize: 13,
                  ),
                ),
                if ((detail ?? '').trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    detail!,
                    style: const TextStyle(
                      fontFamily: TraceFonts.spaceGrotesk,
                      color: TraceColors.textMuted,
                      fontSize: 12,
                      height: 1.45,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class TraceLoadingButtonContent extends StatelessWidget {
  const TraceLoadingButtonContent({
    super.key,
    required this.label,
    this.loading = false,
    this.loadingLabel,
    this.icon,
    this.textStyle,
    this.spinnerColor,
    this.gap = 8,
  });

  final String label;
  final bool loading;
  final String? loadingLabel;
  final IconData? icon;
  final TextStyle? textStyle;
  final Color? spinnerColor;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final resolvedLabel = loading ? (loadingLabel ?? label) : label;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (loading) ...[
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: spinnerColor == null
                  ? null
                  : AlwaysStoppedAnimation<Color>(spinnerColor!),
            ),
          ),
          SizedBox(width: gap),
        ] else if (icon != null) ...[
          Icon(icon, size: 16),
          SizedBox(width: gap),
        ],
        Flexible(
          child: Text(
            resolvedLabel,
            overflow: TextOverflow.ellipsis,
            style: textStyle,
          ),
        ),
      ],
    );
  }
}
