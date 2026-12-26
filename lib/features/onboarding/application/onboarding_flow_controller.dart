import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../kotlin_bridge/android_sms_bridge.dart';
import '../../../kotlin_bridge/import_progress_controller.dart';
import 'user_profile_controller.dart';

enum OnboardingStep {
  welcome,
  profileSetup,
  permissionPrimer,
  importSelection,
  importProgress,
  permissionDenied,
}

enum ImportRange {
  oneMonth('1 Month', 1),
  threeMonths('3 Months', 3),
  sixMonths('6 Months', 6),
  twelveMonths('12 Months', 12),
  allTime('All Time', null);

  const ImportRange(this.label, this.months);

  final String label;
  final int? months;
}

class OnboardingFlowState {
  const OnboardingFlowState({
    this.step = OnboardingStep.welcome,
    this.displayName = '',
    this.selectedRange = ImportRange.sixMonths,
  });

  final OnboardingStep step;
  final String displayName;
  final ImportRange selectedRange;

  OnboardingFlowState copyWith({
    OnboardingStep? step,
    String? displayName,
    ImportRange? selectedRange,
  }) {
    return OnboardingFlowState(
      step: step ?? this.step,
      displayName: displayName ?? this.displayName,
      selectedRange: selectedRange ?? this.selectedRange,
    );
  }
}

final onboardingFlowControllerProvider =
    NotifierProvider.autoDispose<OnboardingFlowController, OnboardingFlowState>(
      OnboardingFlowController.new,
    );

class OnboardingFlowController
    extends AutoDisposeNotifier<OnboardingFlowState> {
  @override
  OnboardingFlowState build() => const OnboardingFlowState();

  void goTo(OnboardingStep step) {
    state = state.copyWith(step: step);
  }

  void updateDisplayName(String value) {
    state = state.copyWith(displayName: value);
  }

  void selectImportRange(ImportRange range) {
    state = state.copyWith(selectedRange: range);
  }

  /// Starts the real SMS import. Progress arrives through
  /// [traceImportProgressProvider].
  Future<void> startImport() async {
    ref.read(traceImportProgressProvider.notifier).start();
    final started = await AndroidSmsBridge.requestBulkImport(
      months: state.selectedRange.months,
    );
    if (!started) {
      ref.read(traceImportProgressProvider.notifier).reset();
    }
    goTo(
      started ? OnboardingStep.importProgress : OnboardingStep.permissionDenied,
    );
  }

  Future<void> finish({required bool smsPermissionGranted}) async {
    ref.read(traceImportProgressProvider.notifier).reset();
    await ref
        .read(userProfileControllerProvider.notifier)
        .completeOnboarding(
          displayName: state.displayName.trim(),
          smsPermissionGranted: smsPermissionGranted,
        );
  }
}
