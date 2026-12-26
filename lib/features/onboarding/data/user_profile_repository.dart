import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/hive/hive_service.dart';
import '../domain/user_profile.dart';

const _userProfileKey = 'track.user_profile';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences override is required.');
});

final userProfileRepositoryProvider = Provider<UserProfileRepository>((ref) {
  return UserProfileRepository(ref.watch(sharedPreferencesProvider));
});

class UserProfileRepository {
  const UserProfileRepository(this._sharedPreferences);

  final SharedPreferences _sharedPreferences;

  UserProfile read() {
    final hive = HiveService.instance;
    final hiveName = hive.getUserName();
    final hiveSetup = hive.isSetupComplete();
    final hivePalette = hive.getThemePalette();
    final hiveSmsPermission = hive.isSmsPermissionGranted();
    if (hiveName != null ||
        hiveSetup ||
        hivePalette != null ||
        hiveSmsPermission) {
      return UserProfile(
        displayName: hiveName ?? '',
        accentColor: TraceAccent.values.byName(
          hivePalette ?? TraceAccent.amber.name,
        ),
        onboardingComplete: hiveSetup,
        smsPermissionGranted: hiveSmsPermission,
      );
    }

    final source = _sharedPreferences.getString(_userProfileKey);
    if (source == null || source.isEmpty) {
      return UserProfile.initial();
    }
    final profile = UserProfile.fromJson(source);
    save(profile);
    return profile;
  }

  Future<void> save(UserProfile profile) async {
    final hive = HiveService.instance;
    await hive.setUserName(profile.displayName);
    await hive.setSetupComplete(profile.onboardingComplete);
    await hive.setThemePalette(profile.accentColor.name);
    await hive.setSmsPermissionGranted(profile.smsPermissionGranted);
    await _sharedPreferences.setString(_userProfileKey, profile.toJson());
  }
}
