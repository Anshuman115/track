import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/trace_theme.dart';
import '../../../core/feedback/trace_feedback.dart';
import '../../../data/trace/trace_app_controller.dart';
import 'components/settings_top_bar.dart';

class CategoryManagerScreen extends ConsumerWidget {
  const CategoryManagerScreen({super.key});

  static const routePath = '/settings/categories';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(
      traceAppControllerProvider.select((state) => state.categories),
    );

    return Scaffold(
      backgroundColor: TraceColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const SettingsTopBar(title: 'CATEGORY MANAGER'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _addCategory(context, ref),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Category'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...categories.map(
                    (category) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: TraceColors.border),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              category,
                              style: const TextStyle(
                                fontFamily: TraceFonts.spaceGrotesk,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: TraceColors.textPrimary,
                              ),
                            ),
                          ),
                          if (_lockedCategories.contains(category))
                            Text(
                              'LOCKED',
                              style: monoStyle(
                                size: 10,
                                color: TraceColors.textMuted,
                                weight: FontWeight.w700,
                              ),
                            )
                          else ...[
                            IconButton(
                              onPressed: () =>
                                  _renameCategory(context, ref, category),
                              icon: const Icon(
                                Icons.edit_outlined,
                                color: TraceColors.textMuted,
                              ),
                            ),
                            IconButton(
                              onPressed: () =>
                                  _deleteCategory(context, ref, category),
                              icon: const Icon(
                                Icons.delete_outline,
                                color: TraceColors.error,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addCategory(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: TraceColors.surface,
        title: const Text(
          'Add Category',
          style: TextStyle(
            fontFamily: TraceFonts.spaceGrotesk,
            color: TraceColors.textPrimary,
          ),
        ),
        content: TextField(
          controller: controller,
          style: const TextStyle(
            fontFamily: TraceFonts.spaceGrotesk,
            color: TraceColors.textPrimary,
          ),
          decoration: const InputDecoration(hintText: 'Category name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (value == null || value.isEmpty) return;
    ref.read(traceAppControllerProvider.notifier).addCategory(value);
    if (context.mounted) {
      showTraceFeedback(
        context,
        message: 'Category added',
        kind: TraceFeedbackKind.success,
      );
    }
  }

  Future<void> _renameCategory(
    BuildContext context,
    WidgetRef ref,
    String category,
  ) async {
    final controller = TextEditingController(text: category);
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: TraceColors.surface,
        title: const Text(
          'Rename Category',
          style: TextStyle(
            fontFamily: TraceFonts.spaceGrotesk,
            color: TraceColors.textPrimary,
          ),
        ),
        content: TextField(
          controller: controller,
          style: const TextStyle(
            fontFamily: TraceFonts.spaceGrotesk,
            color: TraceColors.textPrimary,
          ),
          decoration: const InputDecoration(hintText: 'Category name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (value == null || value.isEmpty || value == category) return;
    ref
        .read(traceAppControllerProvider.notifier)
        .renameCategory(category, value);
    if (context.mounted) {
      showTraceFeedback(
        context,
        message: 'Category renamed',
        kind: TraceFeedbackKind.success,
      );
    }
  }

  Future<void> _deleteCategory(
    BuildContext context,
    WidgetRef ref,
    String category,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: TraceColors.surface,
        title: const Text(
          'Delete Category?',
          style: TextStyle(
            fontFamily: TraceFonts.spaceGrotesk,
            color: TraceColors.textPrimary,
          ),
        ),
        content: Text(
          '$category will be removed. Any transactions or templates using it will move to Uncategorized.',
          style: const TextStyle(
            fontFamily: TraceFonts.spaceGrotesk,
            color: TraceColors.textMuted,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: TraceColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    ref.read(traceAppControllerProvider.notifier).deleteCategory(category);
    if (context.mounted) {
      showTraceFeedback(
        context,
        message: 'Category deleted',
        kind: TraceFeedbackKind.success,
      );
    }
  }
}

const _lockedCategories = <String>{'Income', 'Self Transfer', 'Uncategorized'};
