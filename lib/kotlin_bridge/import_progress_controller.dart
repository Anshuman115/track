import 'package:flutter_riverpod/flutter_riverpod.dart';

class TraceImportProgress {
  const TraceImportProgress({
    required this.inProgress,
    required this.total,
    required this.processed,
    required this.done,
    required this.institutions,
  });

  const TraceImportProgress.initial()
    : inProgress = false,
      total = 0,
      processed = 0,
      done = false,
      institutions = const {};

  final bool inProgress;
  final int total;
  final int processed;
  final bool done;
  final Map<String, int> institutions;

  TraceImportProgress copyWith({
    bool? inProgress,
    int? total,
    int? processed,
    bool? done,
    Map<String, int>? institutions,
  }) {
    return TraceImportProgress(
      inProgress: inProgress ?? this.inProgress,
      total: total ?? this.total,
      processed: processed ?? this.processed,
      done: done ?? this.done,
      institutions: institutions ?? this.institutions,
    );
  }
}

final traceImportProgressProvider =
    NotifierProvider<TraceImportProgressController, TraceImportProgress>(
      TraceImportProgressController.new,
    );

class TraceImportProgressController extends Notifier<TraceImportProgress> {
  @override
  TraceImportProgress build() => const TraceImportProgress.initial();

  void start() {
    state = const TraceImportProgress(
      inProgress: true,
      total: 0,
      processed: 0,
      done: false,
      institutions: {},
    );
  }

  void ingestBatch({
    required int total,
    required int offset,
    required bool done,
    required List<Map<String, dynamic>> messages,
  }) {
    final institutions = <String, int>{...state.institutions};
    for (final message in messages) {
      final sender = (message['sender'] as String? ?? 'UNKNOWN').trim();
      institutions.update(sender, (value) => value + 1, ifAbsent: () => 1);
    }

    state = state.copyWith(
      inProgress: !done,
      total: total,
      processed: offset + messages.length,
      done: done,
      institutions: institutions,
    );
  }

  void reset() {
    state = const TraceImportProgress.initial();
  }
}
