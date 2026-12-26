import 'dart:convert';

enum TraceAccent { emerald, violet, purple, crimson, red, sapphire, amber }

class UserProfile {
  const UserProfile({
    required this.displayName,
    required this.accentColor,
    required this.onboardingComplete,
    required this.smsPermissionGranted,
  });

  factory UserProfile.initial() {
    return const UserProfile(
      displayName: '',
      accentColor: TraceAccent.amber,
      onboardingComplete: false,
      smsPermissionGranted: false,
    );
  }

  factory UserProfile.fromJson(String source) {
    final map = jsonDecode(source) as Map<String, dynamic>;
    return UserProfile.fromMap(map);
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      displayName: map['displayName'] as String? ?? '',
      accentColor: TraceAccent.values.byName(
        map['accentColor'] as String? ?? TraceAccent.amber.name,
      ),
      onboardingComplete: map['onboardingComplete'] as bool? ?? false,
      smsPermissionGranted: map['smsPermissionGranted'] as bool? ?? false,
    );
  }

  final String displayName;
  final TraceAccent accentColor;
  final bool onboardingComplete;
  final bool smsPermissionGranted;

  String toJson() {
    return jsonEncode(toMap());
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'displayName': displayName,
      'accentColor': accentColor.name,
      'onboardingComplete': onboardingComplete,
      'smsPermissionGranted': smsPermissionGranted,
    };
  }

  UserProfile copyWith({
    String? displayName,
    TraceAccent? accentColor,
    bool? onboardingComplete,
    bool? smsPermissionGranted,
  }) {
    return UserProfile(
      displayName: displayName ?? this.displayName,
      accentColor: accentColor ?? this.accentColor,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      smsPermissionGranted: smsPermissionGranted ?? this.smsPermissionGranted,
    );
  }
}
