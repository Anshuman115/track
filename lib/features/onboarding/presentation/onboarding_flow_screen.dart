import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../app/theme/trace_theme.dart';
import '../../../core/widgets/trace_loading.dart';
import '../../../data/trace/trace_models.dart';
import '../../../data/trace/trace_app_controller.dart';
import '../../../kotlin_bridge/import_progress_controller.dart';
import '../../monthly_picture/presentation/monthly_picture_screen.dart';
import '../application/onboarding_flow_controller.dart';

class OnboardingFlowScreen extends ConsumerStatefulWidget {
  const OnboardingFlowScreen({super.key});

  static const routePath = '/onboarding';

  @override
  ConsumerState<OnboardingFlowScreen> createState() =>
      _OnboardingFlowScreenState();
}

class _OnboardingFlowScreenState extends ConsumerState<OnboardingFlowScreen> {
  late final TextEditingController _displayNameController;
  String? _busyAction;
  String? _busyMessage;

  @override
  void initState() {
    super.initState();
    final state = ref.read(onboardingFlowControllerProvider);
    _displayNameController = TextEditingController(text: state.displayName);
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    super.dispose();
  }

  Future<void> _navigateHome() async {
    if (!mounted) {
      return;
    }
    context.go(MonthlyPictureScreen.routePath);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingFlowControllerProvider);
    final controller = ref.read(onboardingFlowControllerProvider.notifier);
    final palette = Theme.of(context).colorScheme;

    if (_displayNameController.text != state.displayName) {
      _displayNameController.value = TextEditingValue(
        text: state.displayName,
        selection: TextSelection.collapsed(offset: state.displayName.length),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: _buildStep(context, state, controller),
              ),
            ),
            if (_showStepDots(state.step))
              Positioned(
                left: 0,
                top: MediaQuery.of(context).size.height * 0.34,
                child: _StepDots(step: state.step, accent: palette.primary),
              ),
            TraceLoadingOverlay(
              visible: _busyAction != null,
              label: _busyMessage ?? 'Working on setup',
              detail: 'Please wait while Track completes this step.',
            ),
          ],
        ),
      ),
    );
  }

  bool _showStepDots(OnboardingStep step) {
    return step != OnboardingStep.permissionPrimer &&
        step != OnboardingStep.permissionDenied;
  }

  Widget _buildStep(
    BuildContext context,
    OnboardingFlowState state,
    OnboardingFlowController controller,
  ) {
    switch (state.step) {
      case OnboardingStep.welcome:
        return _WelcomeStep(
          onTap: () => controller.goTo(OnboardingStep.profileSetup),
        );
      case OnboardingStep.profileSetup:
        return _ProfileSetupStep(
          displayNameController: _displayNameController,
          onNameChanged: controller.updateDisplayName,
          onContinue: () => controller.goTo(OnboardingStep.permissionPrimer),
        );
      case OnboardingStep.permissionPrimer:
        return _PermissionPrimerStep(
          continueBusy: _busyAction == 'grant_permission',
          onContinue: () => _runBusyAction(
            action: 'grant_permission',
            message: 'Requesting SMS permission',
            work: () async {
              final status = await Permission.sms.request();
              if (!mounted) {
                return;
              }
              if (!status.isGranted) {
                controller.goTo(OnboardingStep.permissionDenied);
                return;
              }
              // Optional: only used to announce a captured transaction.
              await Permission.notification.request();
              if (!mounted) return;
              controller.goTo(OnboardingStep.importSelection);
            },
          ),
          onNotNow: () => controller.goTo(OnboardingStep.permissionDenied),
        );
      case OnboardingStep.importSelection:
        return _ImportSelectionStep(
          selectedRange: state.selectedRange,
          onSelectRange: controller.selectImportRange,
          startBusy: _busyAction == 'start_import',
          onStartImport: () => _runBusyAction(
            action: 'start_import',
            message: 'Preparing import',
            work: controller.startImport,
          ),
        );
      case OnboardingStep.importProgress:
        return _ImportProgressStep(
          onContinue: () => _runBusyAction(
            action: 'finish_import',
            message: 'Finishing setup',
            work: () async {
              await controller.finish(smsPermissionGranted: true);
              await _navigateHome();
            },
          ),
        );
      case OnboardingStep.permissionDenied:
        return _PermissionDeniedStep(
          openSettingsBusy: _busyAction == 'open_settings',
          continueBusy: _busyAction == 'continue_without_sms',
          onOpenSettings: () => _runBusyAction(
            action: 'open_settings',
            message: 'Opening device settings',
            work: () async {
              await openAppSettings();
              if (!mounted) {
                return;
              }
              controller.goTo(OnboardingStep.permissionPrimer);
            },
          ),
          onContinueWithoutSms: () => _runBusyAction(
            action: 'continue_without_sms',
            message: 'Completing setup without SMS',
            work: () async {
              await controller.finish(smsPermissionGranted: false);
              await _navigateHome();
            },
          ),
        );
    }
  }

  Future<void> _runBusyAction({
    required String action,
    required String message,
    required Future<void> Function() work,
  }) async {
    if (_busyAction != null) return;
    setState(() {
      _busyAction = action;
      _busyMessage = message;
    });
    try {
      await work();
    } finally {
      if (mounted) {
        setState(() {
          _busyAction = null;
          _busyMessage = null;
        });
      }
    }
  }
}

class _StepDots extends StatelessWidget {
  const _StepDots({required this.step, required this.accent});

  final OnboardingStep step;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final currentStep = switch (step) {
      OnboardingStep.welcome => 1,
      OnboardingStep.profileSetup => 2,
      OnboardingStep.permissionPrimer => 3,
      OnboardingStep.importSelection => 4,
      OnboardingStep.importProgress => 5,
      OnboardingStep.permissionDenied => 3,
    };

    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Column(
        children: List<Widget>.generate(
          5,
          (index) => Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(bottom: 6),
            decoration: BoxDecoration(
              border: Border.all(
                color: index < currentStep ? accent : TraceColors.border,
              ),
              color: index < currentStep ? accent : Colors.transparent,
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).colorScheme;

    return Padding(
      key: const ValueKey('welcome'),
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Track',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              color: palette.primary,
              fontWeight: FontWeight.w700,
              fontSize: 48,
              height: 1,
            ),
          ),
          const SizedBox(height: 32),
          Text('On-device only.', style: _bodyMutedStyle),
          Text('No cloud.', style: _bodyMutedStyle),
          Text('No accounts.', style: _bodyMutedStyle),
          const SizedBox(height: 48),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(color: TraceColors.border),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DATA FLOW',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: TraceColors.textMuted,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _FlowNode(label: 'SMS', color: TraceColors.textMuted),
                    const Expanded(
                      child: Divider(color: TraceColors.border, thickness: 1),
                    ),
                    _FlowNode(label: 'TRACK', color: palette.secondary),
                    const Expanded(
                      child: Divider(color: TraceColors.border, thickness: 1),
                    ),
                    _FlowNode(
                      label: 'LOCAL',
                      color: TraceColors.textPrimary,
                      fill: palette.primaryContainer,
                      border: palette.primary,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          _PrimaryActionButton(label: 'Get Started', onTap: onTap),
        ],
      ),
    );
  }
}

class _ProfileSetupStep extends StatelessWidget {
  const _ProfileSetupStep({
    required this.displayNameController,
    required this.onNameChanged,
    required this.onContinue,
  });

  final TextEditingController displayNameController;
  final ValueChanged<String> onNameChanged;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).colorScheme;

    return Padding(
      key: const ValueKey('profile'),
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Profile Setup', style: _screenTitleStyle),
          const SizedBox(height: 8),
          Text(
            'Tell Track what to call you. The name stays on this phone.',
            style: _bodyMutedStyle,
          ),
          const SizedBox(height: 32),
          Text('DISPLAY NAME', style: _sectionLabelStyle),
          const SizedBox(height: 8),
          TextField(
            controller: displayNameController,
            onChanged: onNameChanged,
            style: _bodyPrimaryStyle,
            decoration: InputDecoration(
              hintText: 'e.g. Arjun',
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.zero,
                borderSide: BorderSide(color: palette.primary, width: 2),
              ),
            ),
          ),
          const Spacer(),
          _PrimaryActionButton(label: 'Continue', onTap: onContinue),
        ],
      ),
    );
  }
}

class _PermissionPrimerStep extends StatelessWidget {
  const _PermissionPrimerStep({
    required this.onContinue,
    required this.onNotNow,
    required this.continueBusy,
  });

  final VoidCallback onContinue;
  final VoidCallback onNotNow;
  final bool continueBusy;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).colorScheme;

    return Column(
      key: const ValueKey('primer'),
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: TraceColors.border)),
          ),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: TraceColors.border),
                ),
                child: IconButton(
                  onPressed: onNotNow,
                  icon: const Icon(
                    Icons.chevron_left,
                    color: TraceColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(width: 8, height: 8, color: palette.primary),
              const SizedBox(width: 10),
              Text(
                'PERMISSION REQUIRED',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: TraceColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: _DiagramCard(
                              icon: Icons.message_outlined,
                              label: 'SMS',
                              color: TraceColors.textMuted,
                            ),
                          ),
                          const Expanded(
                            child: Divider(
                              color: TraceColors.border,
                              thickness: 2,
                            ),
                          ),
                          Expanded(
                            child: _DiagramCard(
                              icon: Icons.memory_outlined,
                              label: 'TRACK',
                              color: palette.secondary,
                            ),
                          ),
                          const Expanded(
                            child: Divider(
                              color: TraceColors.border,
                              thickness: 2,
                            ),
                          ),
                          Expanded(
                            child: _DiagramCard(
                              icon: Icons.storage_outlined,
                              label: 'LOCAL',
                              color: TraceColors.textPrimary,
                              borderColor: palette.primary,
                              fill: palette.primaryContainer,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Track reads your bank SMS on this phone and turns them into a spending ledger.',
                        textAlign: TextAlign.center,
                        style: _bodyMutedStyle.copyWith(height: 1.6),
                      ),
                    ],
                  ),
                ),
                _InfoSection(
                  title: 'WHY SMS ACCESS',
                  titleColor: palette.secondary,
                  items: const [
                    _InfoItem(
                      icon: Icons.document_scanner_outlined,
                      title: 'Automatic Transaction Detection',
                      body:
                          'Bank and UPI SMS contain the amount, merchant and account. Track reads them with templates you can edit.',
                    ),
                    _InfoItem(
                      icon: Icons.notifications_active_outlined,
                      title: 'New SMS Capture',
                      body:
                          'New bank SMS are picked up as they arrive. If Track is closed, they are added the next time you open it.',
                    ),
                    _InfoItem(
                      icon: Icons.history,
                      title: 'Historical Import',
                      body:
                          'Scan past SMS to populate your ledger from day one. Choose 1-12 months or all time.',
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('PRIVACY GUARANTEES', style: _sectionLabelStyle),
                      const SizedBox(height: 12),
                      const _GuaranteeItem(
                        icon: Icons.wifi_off,
                        text:
                            'No internet permission. Data leaves this phone only when you copy or share it.',
                      ),
                      const _GuaranteeItem(
                        icon: Icons.lock_outline,
                        text: 'No cloud sync, no accounts, no analytics.',
                      ),
                      const _GuaranteeItem(
                        icon: Icons.visibility_outlined,
                        text:
                            'Chats from phone numbers, OTPs and SMS without an amount are skipped and never stored.',
                      ),
                      const _GuaranteeItem(
                        icon: Icons.storage_outlined,
                        text:
                            'Stored in the app\'s private storage and left out of Android backup.',
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      _PrimaryActionButton(
                        label: 'Continue',
                        icon: Icons.shield_outlined,
                        busy: continueBusy,
                        busyLabel: 'Requesting...',
                        onTap: onContinue,
                      ),
                      const SizedBox(height: 12),
                      _SecondaryActionButton(label: 'Not Now', onTap: onNotNow),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ImportSelectionStep extends StatelessWidget {
  const _ImportSelectionStep({
    required this.selectedRange,
    required this.onSelectRange,
    required this.onStartImport,
    required this.startBusy,
  });

  final ImportRange selectedRange;
  final ValueChanged<ImportRange> onSelectRange;
  final VoidCallback onStartImport;
  final bool startBusy;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).colorScheme;

    return Padding(
      key: const ValueKey('import-selection'),
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Import History', style: _screenTitleStyle),
          const SizedBox(height: 8),
          Text(
            'Select how far back Track should scan your SMS for transactions.',
            style: _bodyMutedStyle,
          ),
          const SizedBox(height: 32),
          for (final range in ImportRange.values) ...[
            GestureDetector(
              onTap: () => onSelectRange(range),
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: range == selectedRange
                        ? palette.primary
                        : TraceColors.border,
                    width: 2,
                  ),
                  color: range == selectedRange
                      ? palette.primaryContainer
                      : Colors.transparent,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      range.label.toUpperCase(),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: range == selectedRange
                            ? TraceColors.textPrimary
                            : TraceColors.textMuted,
                      ),
                    ),
                    if (range == selectedRange)
                      Icon(Icons.check, size: 18, color: palette.primary),
                  ],
                ),
              ),
            ),
          ],
          const Spacer(),
          _PrimaryActionButton(
            label: 'Start Import',
            busy: startBusy,
            busyLabel: 'Starting...',
            onTap: onStartImport,
          ),
        ],
      ),
    );
  }
}

class _ImportProgressStep extends ConsumerWidget {
  const _ImportProgressStep({required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = Theme.of(context).colorScheme;
    final progress = ref.watch(traceImportProgressProvider);
    final ledger = ref.watch(traceAppControllerProvider);
    final fraction = progress.done
        ? 1.0
        : progress.total == 0
        ? 0.0
        : (progress.processed / progress.total).clamp(0.0, 1.0);

    return Padding(
      key: const ValueKey('import-progress'),
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            progress.done ? 'Import Complete' : 'Importing',
            style: _screenTitleStyle,
          ),
          const SizedBox(height: 8),
          Text(
            progress.done
                ? 'Your ledger is ready.'
                : 'Scanning SMS and extracting transactions...',
            style: _bodyMutedStyle,
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            height: 12,
            decoration: BoxDecoration(
              border: Border.all(color: TraceColors.border),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: fraction,
              child: Container(color: palette.primary),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${progress.processed} / ${progress.total} SMS scanned',
                style: monoStyle(size: 12, color: palette.secondary),
              ),
              Text(
                progress.done ? 'Done' : 'Working',
                style: monoStyle(size: 12, color: TraceColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: TraceColors.border),
            ),
            child: Column(
              children: [
                _ImportCountRow(
                  label: 'Transactions added',
                  count: ledger.transactions.length,
                ),
                _ImportCountRow(
                  label: 'Waiting in corrections',
                  count: ledger.corrections.length,
                ),
                _ImportCountRow(
                  label: 'Bank SMS not recognised',
                  count: ledger.rawSms
                      .where((sms) => sms.status == SmsStatus.unrecognized)
                      .length,
                  isLast: true,
                ),
              ],
            ),
          ),
          const Spacer(),
          if (progress.done)
            _PrimaryActionButton(label: 'Continue to Track', onTap: onContinue),
        ],
      ),
    );
  }
}

class _PermissionDeniedStep extends StatelessWidget {
  const _PermissionDeniedStep({
    required this.onOpenSettings,
    required this.onContinueWithoutSms,
    required this.openSettingsBusy,
    required this.continueBusy,
  });

  final VoidCallback onOpenSettings;
  final VoidCallback onContinueWithoutSms;
  final bool openSettingsBusy;
  final bool continueBusy;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).colorScheme;

    return Padding(
      key: const ValueKey('permission-denied'),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              color: palette.primaryContainer,
              alignment: Alignment.center,
              child: const Icon(
                Icons.shield_outlined,
                color: TraceColors.textPrimary,
                size: 28,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'PERMISSION DENIED',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: TraceColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: palette.primary, width: 2),
                color: palette.primaryContainer,
              ),
              padding: const EdgeInsets.all(16),
              child: Text(
                'Track cannot read your SMS inbox, so it cannot build the ledger by itself.',
                style: monoStyle(
                  size: 12,
                  color: TraceColors.textPrimary,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'You can still add transactions by hand or import AI JSON. You can grant SMS access later from the home screen.',
              textAlign: TextAlign.center,
              style: _bodyMutedStyle.copyWith(height: 1.6),
            ),
            const SizedBox(height: 32),
            _PrimaryActionButton(
              label: 'Open Settings',
              busy: openSettingsBusy,
              busyLabel: 'Opening...',
              onTap: onOpenSettings,
            ),
            const SizedBox(height: 12),
            _SecondaryActionButton(
              label: 'Continue Without SMS',
              busy: continueBusy,
              busyLabel: 'Continuing...',
              onTap: onContinueWithoutSms,
            ),
          ],
        ),
      ),
    );
  }
}

class _ImportCountRow extends StatelessWidget {
  const _ImportCountRow({
    required this.label,
    required this.count,
    this.isLast = false,
  });

  final String label;
  final int count;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: TraceColors.border)),
      ),
      child: Row(
        children: [
          Expanded(child: Text(label, style: _bodyPrimaryStyle)),
          Text(
            '$count',
            style: monoStyle(
              size: 12,
              color: Theme.of(context).colorScheme.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _FlowNode extends StatelessWidget {
  const _FlowNode({
    required this.label,
    required this.color,
    this.fill = Colors.transparent,
    this.border,
  });

  final String label;
  final Color color;
  final Color fill;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: fill,
        border: Border.all(
          color: border ?? TraceColors.border,
          width: border == null ? 1 : 2,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      child: Text(
        label,
        style: monoStyle(size: 12, color: color, weight: FontWeight.w500),
      ),
    );
  }
}

class _DiagramCard extends StatelessWidget {
  const _DiagramCard({
    required this.icon,
    required this.label,
    required this.color,
    this.borderColor = TraceColors.border,
    this.fill = Colors.transparent,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color borderColor;
  final Color fill;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 92),
      decoration: BoxDecoration(
        color: fill,
        border: Border.all(color: borderColor, width: 2),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(
            label,
            style: monoStyle(size: 12, color: color, weight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({
    required this.title,
    required this.titleColor,
    required this.items,
  });

  final String title;
  final Color titleColor;
  final List<_InfoItem> items;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: titleColor),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: TraceColors.border),
            ),
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      border: i == items.length - 1
                          ? null
                          : const Border(
                              bottom: BorderSide(color: TraceColors.border),
                            ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(items[i].icon, size: 18, color: palette.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(items[i].title, style: _bodyPrimaryStyle),
                              const SizedBox(height: 2),
                              Text(
                                items[i].body,
                                style: _bodyMutedStyle.copyWith(
                                  fontSize: 12,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoItem {
  const _InfoItem({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;
}

class _GuaranteeItem extends StatelessWidget {
  const _GuaranteeItem({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: palette.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: _bodyMutedStyle.copyWith(fontSize: 12, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryActionButton extends StatelessWidget {
  const _PrimaryActionButton({
    required this.label,
    required this.onTap,
    this.icon,
    this.busy = false,
    this.busyLabel,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool busy;
  final String? busyLabel;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).colorScheme;

    return SizedBox(
      width: double.infinity,
      child: InkWell(
        onTap: busy ? null : onTap,
        child: Container(
          decoration: BoxDecoration(
            color: palette.primary,
            border: Border.all(color: palette.primary, width: 2),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (busy) ...[
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      TraceColors.background,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ] else if (icon != null) ...[
                Icon(icon, size: 16, color: TraceColors.background),
                const SizedBox(width: 8),
              ],
              Text(
                (busy ? (busyLabel ?? label) : label).toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: TraceColors.background,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SecondaryActionButton extends StatelessWidget {
  const _SecondaryActionButton({
    required this.label,
    required this.onTap,
    this.busy = false,
    this.busyLabel,
  });

  final String label;
  final VoidCallback onTap;
  final bool busy;
  final String? busyLabel;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: InkWell(
        onTap: busy ? null : onTap,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: TraceColors.border),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (busy) ...[
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 8),
              ],
              Text(
                (busy ? (busyLabel ?? label) : label).toUpperCase(),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: TraceColors.textMuted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final _screenTitleStyle = TextStyle(
  fontFamily: TraceFonts.spaceGrotesk,
  fontWeight: FontWeight.w700,
  fontSize: 24,
  color: TraceColors.textPrimary,
  letterSpacing: 0.8,
);

final _sectionLabelStyle = TextStyle(
  fontFamily: TraceFonts.spaceGrotesk,
  fontWeight: FontWeight.w700,
  fontSize: 10,
  color: TraceColors.textMuted,
  letterSpacing: 1.2,
);

final _bodyMutedStyle = TextStyle(
  fontFamily: TraceFonts.spaceGrotesk,
  fontSize: 14,
  color: TraceColors.textMuted,
);

final _bodyPrimaryStyle = TextStyle(
  fontFamily: TraceFonts.spaceGrotesk,
  fontSize: 14,
  fontWeight: FontWeight.w500,
  color: TraceColors.textPrimary,
);
