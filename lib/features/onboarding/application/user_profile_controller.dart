import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/user_profile_repository.dart';
import '../domain/user_profile.dart';

final userProfileControllerProvider =
    NotifierProvider<UserProfileController, UserProfile>(
      UserProfileController.new,
    );

class UserProfileController extends Notifier<UserProfile> {
  @override
  UserProfile build() {
    return ref.watch(userProfileRepositoryProvider).read();
  }

  Future<void> saveProfile(UserProfile profile) async {
    state = profile;
    await ref.read(userProfileRepositoryProvider).save(profile);
  }

  Future<void> completeOnboarding({
    required String displayName,
    required bool smsPermissionGranted,
  }) async {
    await saveProfile(
      state.copyWith(
        displayName: displayName,
        onboardingComplete: true,
        smsPermissionGranted: smsPermissionGranted,
      ),
    );
  }

  Future<void> updateAccentColor(TraceAccent accentColor) async {
    await saveProfile(state.copyWith(accentColor: accentColor));
  }

  Future<void> updateDisplayName(String displayName) async {
    await saveProfile(state.copyWith(displayName: displayName));
  }

  Future<void> updateSmsPermissionGranted(bool granted) async {
    await saveProfile(state.copyWith(smsPermissionGranted: granted));
  }
}
