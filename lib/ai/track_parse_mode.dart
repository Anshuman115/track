import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/hive/hive_service.dart';

enum TrackParseMode {
  manual(
    'Template Parser',
    'Read bank SMS on this device with editable templates',
  ),
  autoAi(
    'AI Import',
    'Leave new SMS unparsed, then import the JSON an AI chat returns',
  );

  const TrackParseMode(this.label, this.description);

  final String label;
  final String description;
}

TrackParseMode parseTrackParseMode(String? value) {
  for (final mode in TrackParseMode.values) {
    if (mode.name == value) return mode;
  }
  return TrackParseMode.manual;
}

final trackParseModeProvider =
    NotifierProvider<TrackParseModeController, TrackParseMode>(
      TrackParseModeController.new,
    );

class TrackParseModeController extends Notifier<TrackParseMode> {
  @override
  TrackParseMode build() =>
      parseTrackParseMode(HiveService.instance.getTrackParseMode());

  Future<void> setMode(TrackParseMode mode) async {
    state = mode;
    await HiveService.instance.setTrackParseMode(mode.name);
  }
}
