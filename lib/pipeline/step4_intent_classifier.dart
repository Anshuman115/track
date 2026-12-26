import '../data/trace/trace_models.dart';

enum TracePipelineAction { proceed, saveAndStop, discard }

TracePipelineAction classifyIntent(TemplateIntent intent) {
  return switch (intent) {
    TemplateIntent.debit => TracePipelineAction.proceed,
    TemplateIntent.credit => TracePipelineAction.saveAndStop,
    TemplateIntent.ignore => TracePipelineAction.discard,
  };
}
