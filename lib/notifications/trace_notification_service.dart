import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/intl.dart';

import '../data/trace/trace_models.dart';
import 'trace_notification_handler.dart';

const _channelId = 'track_txns';
const _channelName = 'Track transactions';

class TraceNotificationService {
  TraceNotificationService._();

  static final TraceNotificationService instance = TraceNotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: TraceNotificationHandler.onResponse,
      onDidReceiveBackgroundNotificationResponse:
          onBackgroundTraceNotificationResponse,
    );
    _initialized = true;
  }

  Future<void> maybeNotifyNewTransaction(
    TraceTransaction transaction, {
    required List<String> categories,
  }) async {
    await init();
    if (transaction.isSelfTransfer) {
      await fireSelfTransfer(
        transactionId: transaction.id,
        amount: transaction.amount.toDouble(),
      );
      return;
    }
    if (transaction.category == 'Uncategorized') {
      final suggestions = categories
          .where(
            (entry) =>
                entry != 'Income' &&
                entry != 'Uncategorized' &&
                entry != 'Self Transfer',
          )
          .take(3)
          .toList();
      await fireAction(
        transactionId: transaction.id,
        amount: transaction.amount.toDouble(),
        merchant: transaction.merchant,
        categories: suggestions,
      );
      return;
    }
    await fireInfo(
      transactionId: transaction.id,
      amount: transaction.amount.toDouble(),
      category: transaction.category,
      merchant: transaction.merchant,
    );
  }

  AndroidNotificationDetails _channel({
    List<AndroidNotificationAction> actions = const [],
  }) {
    return AndroidNotificationDetails(
      _channelId,
      _channelName,
      icon: 'ic_stat_track',
      importance: Importance.high,
      priority: Priority.high,
      actions: actions,
    );
  }

  String _formatAmount(double amount) {
    final decimalDigits = amount == amount.roundToDouble() ? 0 : 2;
    return NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: decimalDigits,
    ).format(amount);
  }

  Future<void> fireInfo({
    required String transactionId,
    required double amount,
    required String category,
    required String merchant,
  }) async {
    await _plugin.show(
      transactionId.hashCode,
      'Track',
      'Captured ${_formatAmount(amount)} $category - $merchant',
      NotificationDetails(android: _channel()),
      payload: 'more:$transactionId',
    );
  }

  Future<void> fireAction({
    required String transactionId,
    required double amount,
    required String merchant,
    required List<String> categories,
  }) async {
    final actions = [
      for (final category in categories)
        AndroidNotificationAction(
          'cat:$transactionId:${Uri.encodeComponent(category)}',
          category,
        ),
      AndroidNotificationAction('self:$transactionId', 'Self-Transfer'),
      AndroidNotificationAction('more:$transactionId', 'More...'),
    ];
    await _plugin.show(
      transactionId.hashCode,
      '${_formatAmount(amount)} at $merchant',
      'Choose a category or open details',
      NotificationDetails(android: _channel(actions: actions)),
      payload: 'more:$transactionId',
    );
  }

  Future<void> fireSelfTransfer({
    required String transactionId,
    required double amount,
  }) async {
    await _plugin.show(
      transactionId.hashCode,
      'Track',
      'Self-transfer ${_formatAmount(amount)} skipped',
      NotificationDetails(android: _channel()),
      payload: 'more:$transactionId',
    );
  }
}
