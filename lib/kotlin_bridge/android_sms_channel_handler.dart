import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/trace/trace_app_controller.dart';
import 'android_sms_bridge.dart';
import 'import_progress_controller.dart';

class AndroidSmsChannelHandler {
  AndroidSmsChannelHandler._();

  static bool _initialized = false;

  /// Call after the parser templates are loaded, because queued SMS are
  /// parsed straight away.
  static Future<void> init(WidgetRef ref) async {
    if (_initialized) return;
    _initialized = true;

    Future<void> handle(MethodCall call) async {
      final ledger = ref.read(traceAppControllerProvider.notifier);
      switch (call.method) {
        case 'sms_received':
          ledger.ingestSmsPayloads([
            Map<String, dynamic>.from(call.arguments as Map),
          ]);
        case 'bulk_sms_batch':
          final map = Map<String, dynamic>.from(call.arguments as Map);
          final messages = [
            for (final entry in map['messages'] as List<dynamic>? ?? const [])
              {...Map<String, dynamic>.from(entry as Map), 'source': 'bulk'},
          ];
          ledger.ingestSmsPayloads(messages);
          ref
              .read(traceImportProgressProvider.notifier)
              .ingestBatch(
                total: (map['total'] as int?) ?? messages.length,
                offset: (map['offset'] as int?) ?? 0,
                done: map['done'] == true,
                messages: messages,
              );
      }
    }

    AndroidSmsBridge.smsChannel.setMethodCallHandler(handle);
    AndroidSmsBridge.importChannel.setMethodCallHandler(handle);
    final pending = await AndroidSmsBridge.drainPendingSms();
    if (pending.isNotEmpty) {
      ref.read(traceAppControllerProvider.notifier).ingestSmsPayloads(pending);
    }
  }
}
