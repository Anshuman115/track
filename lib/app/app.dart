import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/settings/application/trace_template_store_controller.dart';
import 'router/app_router.dart';
import 'theme/trace_theme.dart';
import '../kotlin_bridge/android_sms_channel_handler.dart';
import '../notifications/trace_notification_handler.dart';
import '../notifications/trace_notification_service.dart';

class TraceApp extends ConsumerStatefulWidget {
  const TraceApp({super.key});

  @override
  ConsumerState<TraceApp> createState() => _TraceAppState();
}

class _TraceAppState extends ConsumerState<TraceApp> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      try {
        await ref.read(traceTemplateStoreProvider.notifier).ensureLoaded();
      } catch (error, stackTrace) {
        debugPrint('Template startup failed: $error\n$stackTrace');
      }

      try {
        await TraceNotificationService.instance.init();
      } catch (error, stackTrace) {
        debugPrint('Notification startup failed: $error\n$stackTrace');
      }

      try {
        await AndroidSmsChannelHandler.init(ref);
      } catch (error, stackTrace) {
        debugPrint('SMS bridge startup failed: $error\n$stackTrace');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final navigatorKey = ref.watch(appNavigatorKeyProvider);
    final theme = ref.watch(traceThemeProvider);
    TraceNotificationHandler.init(ref, navigatorKey);

    return MaterialApp.router(
      title: 'Track',
      debugShowCheckedModeBanner: false,
      theme: theme,
      routerConfig: router,
    );
  }
}
