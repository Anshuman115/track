import 'trace_models.dart';

class TraceCategoryTotal {
  const TraceCategoryTotal({
    required this.name,
    required this.amount,
    required this.fill,
  });

  final String name;
  final int amount;
  final double fill;
}

class TraceMonthlySummary {
  const TraceMonthlySummary({
    required this.spent,
    required this.received,
    required this.correctionCount,
    required this.comparisonFraction,
    required this.projectedSpend,
    required this.categories,
    required this.hasData,
  });

  final int spent;
  final int received;
  final int correctionCount;
  final double comparisonFraction;
  final int projectedSpend;
  final List<TraceCategoryTotal> categories;
  final bool hasData;
}

TraceMonthlySummary buildMonthlySummary({
  required DateTime selectedMonth,
  required List<TraceTransaction> transactions,
  required List<TraceCorrection> corrections,
}) {
  final monthlyTransactions =
      transactions
          .where(
            (transaction) => isSameMonth(transaction.dateTime, selectedMonth),
          )
          .toList()
        ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  final previousMonth = DateTime(selectedMonth.year, selectedMonth.month - 1);
  final previousTransactions = transactions
      .where((transaction) => isSameMonth(transaction.dateTime, previousMonth))
      .toList();

  final spent = monthlyTransactions
      .where(countsTowardSpend)
      .fold<int>(0, (sum, transaction) => sum + spendContribution(transaction));
  final received = monthlyTransactions
      .where((transaction) => transaction.direction == TraceDirection.credit)
      .fold<int>(0, (sum, transaction) => sum + transaction.amount);
  final previousSpent = previousTransactions
      .where(countsTowardSpend)
      .fold<int>(0, (sum, transaction) => sum + spendContribution(transaction));

  final correctionCount = corrections.where((correction) {
    final transaction = transactions
        .where((entry) => entry.id == correction.transactionId)
        .firstOrNull;
    return transaction != null &&
        isSameMonth(transaction.dateTime, selectedMonth);
  }).length;

  final categoryAmounts = <String, int>{};
  for (final transaction in monthlyTransactions.where(countsTowardSpend)) {
    categoryAmounts.update(
      transaction.category,
      (value) => value + spendContribution(transaction),
      ifAbsent: () => spendContribution(transaction),
    );
  }
  final topAmount = categoryAmounts.values.isEmpty
      ? 1
      : categoryAmounts.values.reduce((a, b) => a > b ? a : b);
  final categories = categoryAmounts.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  final today = DateTime.now();
  final isCurrentMonth = isSameMonth(today, selectedMonth);
  final dayCount = DateTime(selectedMonth.year, selectedMonth.month + 1, 0).day;
  final elapsedDays = isCurrentMonth ? today.day.clamp(1, dayCount) : dayCount;
  final projectedSpend = elapsedDays == 0
      ? spent
      : ((spent / elapsedDays) * dayCount).round();

  return TraceMonthlySummary(
    spent: spent,
    received: received,
    correctionCount: correctionCount,
    comparisonFraction: previousSpent == 0
        ? 0
        : (spent - previousSpent) / previousSpent,
    projectedSpend: projectedSpend,
    categories: categories
        .map(
          (entry) => TraceCategoryTotal(
            name: entry.key,
            amount: entry.value,
            fill: topAmount == 0 ? 0 : entry.value / topAmount,
          ),
        )
        .toList(),
    hasData: monthlyTransactions.isNotEmpty,
  );
}

bool countsTowardSpend(TraceTransaction transaction) {
  return transaction.direction == TraceDirection.debit &&
      !transaction.isSelfTransfer &&
      transaction.category != 'Self Transfer';
}

int spendContribution(TraceTransaction transaction) {
  return transaction.personalShareAmount ?? transaction.amount;
}

bool isSameMonth(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month;

extension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
