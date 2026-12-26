import 'dart:convert';

import '../../features/onboarding/domain/user_profile.dart';
import '../trace/trace_app_state.dart';

class TraceBackupPayload {
  const TraceBackupPayload({required this.profile, required this.data});

  final UserProfile profile;
  final TraceAppState data;
}

String encodeTraceBackup({
  required UserProfile profile,
  required TraceAppState data,
}) {
  return const JsonEncoder.withIndent('  ').convert({
    'schemaVersion': 1,
    'profile': profile.toMap(),
    'data': data.toMap(),
  });
}

TraceBackupPayload decodeTraceBackup(String source) {
  final decoded = jsonDecode(source);
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('Backup must be a JSON object.');
  }

  final profileMap = decoded['profile'];
  final dataMap = decoded['data'];
  if (profileMap is! Map) {
    throw const FormatException('Backup is missing a valid profile block.');
  }
  if (dataMap is! Map) {
    throw const FormatException('Backup is missing a valid data block.');
  }

  return TraceBackupPayload(
    profile: UserProfile.fromMap(Map<String, dynamic>.from(profileMap)),
    data: TraceAppState.fromMap(Map<String, dynamic>.from(dataMap)),
  );
}
