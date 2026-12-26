import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/trace/trace_app_repository.dart';
import '../../../data/trace/trace_insights.dart';
import '../../../data/trace/trace_models.dart';
import 'selected_month_provider.dart';

final allTransactionsProvider = StreamProvider<List<TraceTransaction>>((ref) {
  final db = ref.watch(traceAppRepositoryProvider).database;
  return db.watchAllTransactions();
});

final allCorrectionsProvider = StreamProvider<List<TraceCorrection>>((ref) {
  final db = ref.watch(traceAppRepositoryProvider).database;
  return db.watchAllCorrections();
});

final monthlySummaryProvider = Provider<AsyncValue<TraceMonthlySummary>>((ref) {
  final selectedMonth = ref.watch(selectedMonthProvider);
  final transactions = ref.watch(allTransactionsProvider);
  final corrections = ref.watch(allCorrectionsProvider);

  if (transactions.hasError) {
    return AsyncValue.error(
      transactions.error!,
      transactions.stackTrace ?? StackTrace.current,
    );
  }
  if (corrections.hasError) {
    return AsyncValue.error(
      corrections.error!,
      corrections.stackTrace ?? StackTrace.current,
    );
  }
  if (!transactions.hasValue || !corrections.hasValue) {
    return const AsyncValue.loading();
  }

  return AsyncValue.data(
    buildMonthlySummary(
      selectedMonth: selectedMonth,
      transactions: transactions.value!,
      corrections: corrections.value!,
    ),
  );
});
