import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/correction_queue/presentation/correction_queue_screen.dart';
import '../../features/ledger/presentation/ledger_screen.dart';
import '../../features/monthly_picture/presentation/ai_transaction_import_screen.dart';
import '../../features/monthly_picture/presentation/monthly_picture_screen.dart';
import '../../features/onboarding/application/user_profile_controller.dart';
import '../../features/onboarding/presentation/onboarding_flow_screen.dart';
import '../../features/settings/presentation/accent_color_screen.dart';
import '../../features/settings/presentation/ai_settings_screen.dart';
import '../../features/settings/presentation/bulk_reimport_screen.dart';
import '../../features/settings/presentation/category_manager_screen.dart';
import '../../features/settings/presentation/json_import_screen.dart';
import '../../features/settings/presentation/raw_template_json_editor_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/settings/presentation/single_sms_screen.dart';
import '../../features/settings/presentation/sms_audit_log_screen.dart';
import '../../features/transaction_detail/presentation/transaction_detail_screen.dart';

final appNavigatorKeyProvider = Provider<GlobalKey<NavigatorState>>((ref) {
  return GlobalKey<NavigatorState>();
});

final appRouterProvider = Provider<GoRouter>((ref) {
  final isOnboardingComplete = ref.watch(
    userProfileControllerProvider.select(
      (profile) => profile.onboardingComplete,
    ),
  );
  final navigatorKey = ref.watch(appNavigatorKeyProvider);

  return GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: isOnboardingComplete
        ? MonthlyPictureScreen.routePath
        : OnboardingFlowScreen.routePath,
    routes: [
      GoRoute(
        path: OnboardingFlowScreen.routePath,
        builder: (context, state) => const OnboardingFlowScreen(),
      ),
      GoRoute(
        path: MonthlyPictureScreen.routePath,
        builder: (context, state) => const MonthlyPictureScreen(),
      ),
      GoRoute(
        path: AiTransactionImportScreen.routePath,
        builder: (context, state) => const AiTransactionImportScreen(),
      ),
      GoRoute(
        path: LedgerScreen.routePath,
        builder: (context, state) => const LedgerScreen(),
      ),
      GoRoute(
        path: CorrectionQueueScreen.routePath,
        builder: (context, state) => const CorrectionQueueScreen(),
      ),
      GoRoute(
        path: SettingsScreen.routePath,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AccentColorScreen.routePath,
        builder: (context, state) => const AccentColorScreen(),
      ),
      GoRoute(
        path: CategoryManagerScreen.routePath,
        builder: (context, state) => const CategoryManagerScreen(),
      ),
      GoRoute(
        path: AiSettingsScreen.routePath,
        builder: (context, state) => const AiSettingsScreen(),
      ),
      GoRoute(
        path: JsonImportScreen.routePath,
        builder: (context, state) => const JsonImportScreen(),
      ),
      GoRoute(
        path: RawTemplateJsonEditorScreen.routePath,
        builder: (context, state) => RawTemplateJsonEditorScreen(
          launchData: state.extra as RawTemplateConsoleLaunchData?,
        ),
      ),
      GoRoute(
        path: BulkReimportScreen.routePath,
        builder: (context, state) => const BulkReimportScreen(),
      ),
      GoRoute(
        path: SmsAuditLogScreen.routePath,
        builder: (context, state) => const SmsAuditLogScreen(),
      ),
      GoRoute(
        path: '${SingleSmsScreen.routeBase}/:smsId',
        builder: (context, state) =>
            SingleSmsScreen(smsId: state.pathParameters['smsId']!),
      ),
      GoRoute(
        path: '${TransactionDetailScreen.routeBase}/:transactionId',
        builder: (context, state) => TransactionDetailScreen(
          transactionId: state.pathParameters['transactionId']!,
        ),
      ),
    ],
  );
});
