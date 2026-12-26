import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../data/hive/hive_service.dart';

final selectedMonthProvider =
    NotifierProvider<SelectedMonthController, DateTime>(
      SelectedMonthController.new,
    );

class SelectedMonthController extends Notifier<DateTime> {
  @override
  DateTime build() {
    final fallback = DateTime(DateTime.now().year, DateTime.now().month);
    return fallback;
  }

  Future<void> setMonth(DateTime month) async {
    final normalized = DateTime(month.year, month.month);
    state = normalized;
    await HiveService.instance.setLastSelectedMonth(
      DateFormat('yyyy-MM').format(normalized),
    );
  }
}
