import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/feedback/trace_feedback.dart';
import '../data/trace/trace_app_controller.dart';
import '../features/transaction_detail/presentation/transaction_detail_screen.dart';

class TraceNotificationHandler {
  TraceNotificationHandler._();

  static WidgetRef? _ref;
  static GlobalKey<NavigatorState>? _navigatorKey;

  static void init(WidgetRef ref, GlobalKey<NavigatorState> navigatorKey) {
    _ref = ref;
    _navigatorKey = navigatorKey;
  }

  static void onResponse(NotificationResponse response) {
    final payload = response.actionId ?? response.payload;
    if (payload == null) return;
    _dispatch(payload);
  }

  static void onBackgroundResponse(NotificationResponse response) {}

  static void _dispatch(String payload) {
    if (payload.startsWith('cat:')) {
      _handleCategoryTap(payload);
    } else if (payload.startsWith('self:')) {
      _handleSelfTransfer(payload);
    } else if (payload.startsWith('more:')) {
      _handleMore(payload);
    }
  }

  static void _handleCategoryTap(String payload) {
    final parts = payload.split(':');
    if (parts.length != 3) return;
    final transactionId = parts[1];
    final category = Uri.decodeComponent(parts[2]);

    final ref = _ref;
    if (ref == null) return;
    ref
        .read(traceAppControllerProvider.notifier)
        .updateTransactionCategory(transactionId, category);
    final context = _navigatorKey?.currentContext;
    if (context != null) {
      showTraceFeedback(
        context,
        message: 'Category changed to $category',
        kind: TraceFeedbackKind.success,
      );
    }
  }

  static void _handleSelfTransfer(String payload) {
    final parts = payload.split(':');
    if (parts.length != 2) return;
    final transactionId = parts[1];

    final ref = _ref;
    final context = _navigatorKey?.currentContext;
    if (ref == null || context == null) return;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Mark as Self Transfer?'),
        content: const Text(
          'This will move the transaction to Self Transfer and exclude it from monthly spend totals.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              ref
                  .read(traceAppControllerProvider.notifier)
                  .markSelfTransfer(transactionId);
              showTraceFeedback(
                context,
                message: 'Marked as self-transfer',
                kind: TraceFeedbackKind.success,
              );
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  static void _handleMore(String payload) {
    final parts = payload.split(':');
    if (parts.length != 2) return;
    final transactionId = parts[1];
    final context = _navigatorKey?.currentContext;
    if (context == null) return;
    context.push('${TransactionDetailScreen.routeBase}/$transactionId');
  }
}

@pragma('vm:entry-point')
void onBackgroundTraceNotificationResponse(NotificationResponse response) {
  TraceNotificationHandler.onBackgroundResponse(response);
}
