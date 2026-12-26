import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database/trace_database.dart';
import 'trace_app_state.dart';

final traceAppRepositoryProvider = Provider<TraceAppRepository>((ref) {
  throw UnimplementedError('Track repository must be overridden at startup.');
});

class TraceAppRepository {
  TraceAppRepository._(this._database, this._cachedState);

  final TraceDatabase _database;
  TraceAppState? _cachedState;

  TraceDatabase get database => _database;

  static Future<TraceAppRepository> bootstrap() async {
    final database = TraceDatabase();
    final initialState = await database.loadState();
    return TraceAppRepository._(database, initialState);
  }

  TraceAppState? read() => _cachedState;

  Future<void> save(TraceAppState state) async {
    _cachedState = state;
    await _database.replaceState(state);
  }
}
