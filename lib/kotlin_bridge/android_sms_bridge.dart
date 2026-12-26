import 'package:flutter/services.dart';

class AndroidSmsBridge {
  AndroidSmsBridge._();

  static const MethodChannel smsChannel = MethodChannel(
    'com.trackapp.track/sms',
  );
  static const MethodChannel importChannel = MethodChannel(
    'com.trackapp.track/import',
  );

  /// Returns SMS that arrived while Track was closed and clears that queue.
  static Future<List<Map<String, dynamic>>> drainPendingSms() async =>
      _messages(
        await smsChannel.invokeMethod<List<dynamic>>('drain_pending_sms'),
      );

  /// Returns false when SMS permission is missing and nothing was started.
  static Future<bool> requestBulkImport({int? months}) async {
    final started = await importChannel.invokeMethod<bool>(
      'request_bulk_import',
      <String, Object?>{'months': months},
    );
    return started ?? false;
  }

  static Future<List<Map<String, dynamic>>> fetchSmsForAiImport({
    DateTime? from,
    DateTime? to,
  }) async => _messages(
    await importChannel
        .invokeMethod<List<dynamic>>('fetch_sms_range', <String, Object?>{
          'fromMillis': from?.millisecondsSinceEpoch,
          'toMillis': to?.millisecondsSinceEpoch,
        }),
  );

  static List<Map<String, dynamic>> _messages(List<dynamic>? raw) => [
    for (final entry in raw ?? const <dynamic>[])
      Map<String, dynamic>.from(entry as Map),
  ];
}
