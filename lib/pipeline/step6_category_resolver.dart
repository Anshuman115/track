import '../data/trace/trace_models.dart';

class TraceCategoryResolution {
  const TraceCategoryResolution({
    required this.category,
    required this.isAutoFixed,
    this.suggestions = const [],
  });

  final String category;
  final bool isAutoFixed;
  final List<String> suggestions;
}

TraceCategoryResolution resolveCategory({
  required String merchantRaw,
  required TraceDirection direction,
  required bool isSelfTransfer,
  String? templateCategory,
}) {
  final explicitCategory = templateCategory?.trim();
  if (explicitCategory != null && explicitCategory.isNotEmpty) {
    return TraceCategoryResolution(
      category: explicitCategory,
      isAutoFixed: true,
      suggestions: [explicitCategory],
    );
  }

  if (isSelfTransfer) {
    return const TraceCategoryResolution(
      category: 'Self Transfer',
      isAutoFixed: true,
      suggestions: ['Self Transfer'],
    );
  }

  if (direction == TraceDirection.credit) {
    return const TraceCategoryResolution(
      category: 'Income',
      isAutoFixed: true,
      suggestions: ['Income'],
    );
  }

  final normalized = merchantRaw.toLowerCase();
  final heuristicCategory = switch (normalized) {
    final value
        when _containsAny(value, const [
          'swiggy',
          'zomato',
          'district dining',
          'kitchen',
          'cafe',
          'biryani',
          'kebab',
          'pizza',
          'food',
          'restaurant',
        ]) =>
      'Food & Dining',
    final value
        when _containsAny(value, const [
          'uber',
          'ola',
          'rapido',
          'petrol',
          'fuel',
          'irctc',
          'flight',
          'travel',
          'indigo',
          'air india',
        ]) =>
      'Transport',
    final value
        when _containsAny(value, const [
          'amazon',
          'flipkart',
          'myntra',
          'shop',
          'store',
          'cliq',
          'croma',
        ]) =>
      'Shopping',
    final value
        when _containsAny(value, const [
          'jio',
          'airtel',
          'netflix',
          'spotify',
          'electricity',
          'bill',
          'broadband',
          'subscription',
          'hotstar',
          'prime',
        ]) =>
      'Bills & Utilities',
    final value
        when _containsAny(value, const [
          'movie',
          'bookmyshow',
          'pvr',
          'inox',
          'sports',
          'play',
        ]) =>
      'Entertainment',
    final value
        when _containsAny(value, const [
          'medical',
          'medicals',
          'pharmacy',
          '1mg',
          'hospital',
        ]) =>
      'Bills & Utilities',
    _ => 'Uncategorized',
  };

  return TraceCategoryResolution(
    category: heuristicCategory,
    isAutoFixed: heuristicCategory != 'Uncategorized',
    suggestions: [heuristicCategory],
  );
}

bool _containsAny(String value, List<String> needles) {
  for (final needle in needles) {
    if (value.contains(needle)) {
      return true;
    }
  }
  return false;
}
