import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/trace/trace_app_controller.dart';
import '../../../data/trace/trace_models.dart';
import '../data/trace_template_store_repository.dart';

class TraceTemplateStoreState {
  const TraceTemplateStoreState({
    this.templates = const [],
    this.localOverride = false,
  });

  final List<TraceTemplate> templates;

  /// True when the user has applied edited JSON instead of the bundled set.
  final bool localOverride;

  String get sourceLabel => localOverride ? 'edited' : 'bundled';
}

final traceTemplateStoreProvider =
    NotifierProvider<TraceTemplateStoreController, TraceTemplateStoreState>(
      TraceTemplateStoreController.new,
    );

class TraceTemplateStoreController extends Notifier<TraceTemplateStoreState> {
  TraceTemplateStoreRepository get _repository =>
      ref.read(traceTemplateStoreRepositoryProvider);

  @override
  TraceTemplateStoreState build() => const TraceTemplateStoreState();

  /// Fills an empty ledger with templates. Later starts keep the stored set,
  /// so opening the app never parses the whole history again.
  Future<void> ensureLoaded() async {
    final stored = ref.read(traceAppControllerProvider).templates;
    if (stored.isEmpty) return _reload();
    state = TraceTemplateStoreState(
      templates: stored,
      localOverride: _repository.readLocalJson() != null,
    );
  }

  /// Drops edited JSON and goes back to the bundled templates. Personal
  /// overrides saved from Parser Labs stay.
  Future<void> resetToBundled() async {
    await _repository.discardLocalJson();
    await _reload();
  }

  Future<void> applyLocalJson(String jsonString) async {
    final templates = _repository.parseJsonString(jsonString);
    await _repository.saveLocalJson(jsonString);
    _apply(templates, localOverride: true);
  }

  Future<void> saveParserOverride(TraceTemplate template) async {
    await _repository.saveParserOverride(template);
    await _reload();
  }

  Future<void> deleteParserOverride(String templateId) async {
    await _repository.deleteParserOverride(templateId);
    await _reload();
  }

  Future<void> _reload() async {
    final local = _repository.readLocalJson();
    _apply(
      _repository.parseJsonString(local ?? await _repository.readBundledJson()),
      localOverride: local != null,
    );
  }

  void _apply(List<TraceTemplate> base, {required bool localOverride}) {
    final merged = {for (final entry in base) entry.id: entry};
    for (final override in _repository.parseOverrideTemplates()) {
      merged[override.id] = override.copyWith(
        isModified: true,
        isPreloaded: false,
      );
    }
    final templates = merged.values.toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    ref.read(traceAppControllerProvider.notifier).replaceTemplates(templates);
    state = TraceTemplateStoreState(
      templates: templates,
      localOverride: localOverride,
    );
  }
}
