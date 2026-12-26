import 'package:hive_flutter/hive_flutter.dart';

import 'boxes.dart';

class HiveService {
  HiveService._();
  static final HiveService instance = HiveService._();

  static Future<void> openBoxes() async {
    await Hive.initFlutter();
    await Hive.openBox<dynamic>(HiveBoxes.templateStore);
    await Hive.openBox<dynamic>(HiveBoxes.userSettings);
    await Hive.openBox<dynamic>(HiveBoxes.parserOverrides);
    await Hive.openBox<dynamic>(HiveBoxes.unrecognizedQueue);
    await Hive.openBox<dynamic>(HiveBoxes.messageAudit);
    await Hive.openBox<dynamic>(HiveBoxes.appPrefs);
  }

  String? getUserName() =>
      Hive.box<dynamic>(HiveBoxes.userSettings).get(HiveKeys.userName)
          as String?;

  Future<void> setUserName(String name) =>
      Hive.box<dynamic>(HiveBoxes.userSettings).put(HiveKeys.userName, name);

  bool isSetupComplete() =>
      Hive.box<dynamic>(
            HiveBoxes.userSettings,
          ).get(HiveKeys.setupComplete, defaultValue: false)
          as bool;

  Future<void> setSetupComplete(bool value) => Hive.box<dynamic>(
    HiveBoxes.userSettings,
  ).put(HiveKeys.setupComplete, value);

  String? getThemePalette() =>
      Hive.box<dynamic>(HiveBoxes.userSettings).get(HiveKeys.themePalette)
          as String?;

  Future<void> setThemePalette(String paletteKey) => Hive.box<dynamic>(
    HiveBoxes.userSettings,
  ).put(HiveKeys.themePalette, paletteKey);

  String? getLastSelectedMonth() =>
      Hive.box<dynamic>(HiveBoxes.userSettings).get(HiveKeys.lastSelectedMonth)
          as String?;

  Future<void> setLastSelectedMonth(String month) => Hive.box<dynamic>(
    HiveBoxes.userSettings,
  ).put(HiveKeys.lastSelectedMonth, month);

  bool isSmsPermissionGranted() =>
      Hive.box<dynamic>(
            HiveBoxes.userSettings,
          ).get(HiveKeys.smsPermissionGranted, defaultValue: false)
          as bool;

  Future<void> setSmsPermissionGranted(bool value) => Hive.box<dynamic>(
    HiveBoxes.userSettings,
  ).put(HiveKeys.smsPermissionGranted, value);

  String? getTemplateStoreJson() =>
      Hive.box<dynamic>(HiveBoxes.templateStore).get(HiveKeys.templateStoreJson)
          as String?;

  Future<void> setTemplateStoreJson(String json) => Hive.box<dynamic>(
    HiveBoxes.templateStore,
  ).put(HiveKeys.templateStoreJson, json);

  String? getTemplateEditorDraftJson() =>
      Hive.box<dynamic>(
            HiveBoxes.appPrefs,
          ).get(HiveKeys.templateEditorDraftJson)
          as String?;

  Future<void> setTemplateEditorDraftJson(String json) => Hive.box<dynamic>(
    HiveBoxes.appPrefs,
  ).put(HiveKeys.templateEditorDraftJson, json);

  Map<String, String> getAllParserOverrides() {
    final box = Hive.box<dynamic>(HiveBoxes.parserOverrides);
    return {for (final key in box.keys) key as String: box.get(key) as String};
  }

  Future<void> setParserOverride(String templateId, String json) =>
      Hive.box<dynamic>(HiveBoxes.parserOverrides).put(templateId, json);

  Future<void> deleteParserOverride(String templateId) =>
      Hive.box<dynamic>(HiveBoxes.parserOverrides).delete(templateId);

  Map<String, List<String>> getAllUnrecognized() {
    final box = Hive.box<dynamic>(HiveBoxes.unrecognizedQueue);
    return {
      for (final key in box.keys)
        key as String: List<String>.from(box.get(key) as List),
    };
  }

  Future<void> appendToUnrecognizedQueue(String senderRaw, String body) async {
    final box = Hive.box<dynamic>(HiveBoxes.unrecognizedQueue);
    final existing = List<String>.from(
      box.get(senderRaw, defaultValue: []) as List,
    );
    if (!existing.contains(body)) {
      existing.add(body);
      await box.put(senderRaw, existing);
    }
  }

  Future<void> removeFromUnrecognizedQueue(
    String senderRaw,
    String body,
  ) async {
    final box = Hive.box<dynamic>(HiveBoxes.unrecognizedQueue);
    final existing = List<String>.from(
      box.get(senderRaw, defaultValue: []) as List,
    );
    existing.remove(body);
    if (existing.isEmpty) {
      await box.delete(senderRaw);
    } else {
      await box.put(senderRaw, existing);
    }
  }

  Future<void> clearUnrecognizedQueue() =>
      Hive.box<dynamic>(HiveBoxes.unrecognizedQueue).clear();

  List<Map<String, dynamic>> getMessageAuditTrail() {
    final box = Hive.box<dynamic>(HiveBoxes.messageAudit);
    final items = box.values
        .whereType<Map>()
        .map((value) => Map<String, dynamic>.from(value))
        .toList();
    items.sort(
      (left, right) => ((right['recorded_at_ms'] as int?) ?? 0).compareTo(
        (left['recorded_at_ms'] as int?) ?? 0,
      ),
    );
    return items;
  }

  Future<void> putMessageAudit(
    String key,
    Map<String, dynamic> audit, {
    int maxEntries = 5000,
  }) async {
    final box = Hive.box<dynamic>(HiveBoxes.messageAudit);
    await box.put(key, audit);

    if (box.length <= maxEntries) return;

    final entries =
        box.keys
            .map(
              (entryKey) => (
                key: entryKey,
                recordedAtMs:
                    (Map<String, dynamic>.from(
                          box.get(entryKey) as Map,
                        )['recorded_at_ms']
                        as int?) ??
                    0,
              ),
            )
            .toList()
          ..sort(
            (left, right) => left.recordedAtMs.compareTo(right.recordedAtMs),
          );

    final overflow = box.length - maxEntries;
    for (final entry in entries.take(overflow)) {
      await box.delete(entry.key);
    }
  }

  Future<void> clearMessageAudit() =>
      Hive.box<dynamic>(HiveBoxes.messageAudit).clear();

  bool isTemplateStoreLocalOverride() =>
      Hive.box<dynamic>(
            HiveBoxes.appPrefs,
          ).get(HiveKeys.templateStoreLocalOverride, defaultValue: false)
          as bool;

  Future<void> setTemplateStoreLocalOverride(bool enabled) => Hive.box<dynamic>(
    HiveBoxes.appPrefs,
  ).put(HiveKeys.templateStoreLocalOverride, enabled);

  String? getTrackParseMode() =>
      Hive.box<dynamic>(HiveBoxes.appPrefs).get(HiveKeys.trackParseMode)
          as String?;

  Future<void> setTrackParseMode(String mode) =>
      Hive.box<dynamic>(HiveBoxes.appPrefs).put(HiveKeys.trackParseMode, mode);

  String? getLedgerSortMode() =>
      Hive.box<dynamic>(HiveBoxes.appPrefs).get(HiveKeys.ledgerSortMode)
          as String?;

  Future<void> setLedgerSortMode(String mode) =>
      Hive.box<dynamic>(HiveBoxes.appPrefs).put(HiveKeys.ledgerSortMode, mode);

  String? getLedgerSelectedMonth() =>
      Hive.box<dynamic>(HiveBoxes.appPrefs).get(HiveKeys.ledgerSelectedMonth)
          as String?;

  Future<void> setLedgerSelectedMonth(String month) => Hive.box<dynamic>(
    HiveBoxes.appPrefs,
  ).put(HiveKeys.ledgerSelectedMonth, month);

  Future<void> clearAllBoxes() async {
    await Hive.box<dynamic>(HiveBoxes.templateStore).clear();
    await Hive.box<dynamic>(HiveBoxes.userSettings).clear();
    await Hive.box<dynamic>(HiveBoxes.parserOverrides).clear();
    await Hive.box<dynamic>(HiveBoxes.unrecognizedQueue).clear();
    await Hive.box<dynamic>(HiveBoxes.messageAudit).clear();
    await Hive.box<dynamic>(HiveBoxes.appPrefs).clear();
  }
}
