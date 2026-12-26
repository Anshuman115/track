import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../trace_app_state.dart';
import '../trace_models.dart';

part 'trace_database.g.dart';

class Transactions extends Table {
  TextColumn get id => text()();
  TextColumn get merchant => text()();
  TextColumn get category => text()();
  IntColumn get amount => integer()();
  TextColumn get direction => text()();
  TextColumn get dateLabel => text()();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get accountTag => text()();
  TextColumn get templateId => text()();
  TextColumn get smsId => text()();
  TextColumn get rawSmsBody => text()();
  TextColumn get sender => text()();
  BoolColumn get isFlagged => boolean().withDefault(const Constant(false))();
  BoolColumn get isSelfTransfer =>
      boolean().withDefault(const Constant(false))();
  IntColumn get personalShareAmount => integer().nullable()();
  TextColumn get parsedBy => text().withDefault(const Constant('manual'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Corrections extends Table {
  TextColumn get id => text()();
  TextColumn get type => text()();
  TextColumn get transactionId => text()();
  TextColumn get label => text()();
  TextColumn get detail => text()();
  TextColumn get dateLabel => text()();
  RealColumn get opacity => real()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Templates extends Table {
  TextColumn get id => text()();
  TextColumn get institution => text()();
  TextColumn get senderPattern => text()();
  TextColumn get intent => text()();
  TextColumn get accountTag => text()();
  TextColumn get placeholderPattern => text()();
  TextColumn get regexPattern => text().nullable()();
  TextColumn get forcedCategory => text().nullable()();
  TextColumn get example => text().nullable()();
  TextColumn get confidence => text().nullable()();
  BoolColumn get isPreloaded => boolean().withDefault(const Constant(true))();
  BoolColumn get isModified => boolean().withDefault(const Constant(false))();
  IntColumn get version => integer().withDefault(const Constant(1))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class RawSmsEntries extends Table {
  TextColumn get id => text()();
  TextColumn get sender => text()();
  TextColumn get snippet => text()();
  TextColumn get body => text()();
  TextColumn get status => text()();
  TextColumn get timeLabel => text()();
  DateTimeColumn get receivedAt => dateTime()();
  TextColumn get templateId => text()();
  TextColumn get stage => text()();
  TextColumn get linkedTransactionId => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CategoryEntries extends Table {
  TextColumn get name => text()();

  @override
  Set<Column<Object>> get primaryKey => {name};
}

@DriftDatabase(
  tables: [
    Transactions,
    Corrections,
    Templates,
    RawSmsEntries,
    CategoryEntries,
  ],
)
class TraceDatabase extends _$TraceDatabase {
  TraceDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 3) {
        await migrator.addColumn(transactions, transactions.parsedBy);
      }
    },
  );

  Future<bool> isEmptyState() async {
    final transactionRow = await (select(
      transactions,
    )..limit(1)).getSingleOrNull();
    if (transactionRow != null) return false;
    final correctionRow = await (select(
      corrections,
    )..limit(1)).getSingleOrNull();
    if (correctionRow != null) return false;
    final templateRow = await (select(templates)..limit(1)).getSingleOrNull();
    if (templateRow != null) return false;
    final rawSmsRow = await (select(rawSmsEntries)..limit(1)).getSingleOrNull();
    if (rawSmsRow != null) return false;
    final categoryRow = await (select(
      categoryEntries,
    )..limit(1)).getSingleOrNull();
    return categoryRow == null;
  }

  Future<TraceAppState?> loadState() async {
    final empty = await isEmptyState();
    if (empty) return null;

    final transactionRows = await select(transactions).get();
    final correctionRows = await select(corrections).get();
    final templateRows = await select(templates).get();
    final rawSmsRows = await select(rawSmsEntries).get();
    final categoryRows = await select(categoryEntries).get();

    return TraceAppState(
      transactions:
          transactionRows
              .map(
                (row) => TraceTransaction(
                  id: row.id,
                  merchant: row.merchant,
                  category: row.category,
                  amount: row.amount,
                  direction: TraceDirection.values.byName(row.direction),
                  dateLabel: row.dateLabel,
                  dateTime: row.occurredAt,
                  accountTag: row.accountTag,
                  templateId: row.templateId,
                  smsId: row.smsId,
                  rawSmsBody: row.rawSmsBody,
                  sender: row.sender,
                  isFlagged: row.isFlagged,
                  isSelfTransfer: row.isSelfTransfer,
                  personalShareAmount: row.personalShareAmount,
                  parsedBy: row.parsedBy,
                ),
              )
              .toList()
            ..sort((a, b) => b.dateTime.compareTo(a.dateTime)),
      corrections: correctionRows
          .map(
            (row) => TraceCorrection(
              id: row.id,
              type: CorrectionType.values.byName(row.type),
              transactionId: row.transactionId,
              label: row.label,
              detail: row.detail,
              dateLabel: row.dateLabel,
              opacity: row.opacity,
            ),
          )
          .toList(),
      templates:
          templateRows
              .map(
                (row) => TraceTemplate(
                  id: row.id,
                  institution: row.institution,
                  senderPattern: row.senderPattern,
                  intent: TemplateIntent.values.byName(row.intent),
                  accountTag: row.accountTag,
                  placeholderPattern: row.placeholderPattern,
                  regexPattern: row.regexPattern,
                  forcedCategory: row.forcedCategory,
                  example: row.example,
                  confidence: row.confidence,
                  isPreloaded: row.isPreloaded,
                  isModified: row.isModified,
                  version: row.version,
                ),
              )
              .toList()
            ..sort((a, b) => a.id.compareTo(b.id)),
      rawSms:
          rawSmsRows
              .map(
                (row) => TraceRawSms(
                  id: row.id,
                  sender: row.sender,
                  snippet: row.snippet,
                  body: row.body,
                  status: SmsStatus.values.byName(row.status),
                  timeLabel: row.timeLabel,
                  receivedAt: row.receivedAt,
                  templateId: row.templateId,
                  stage: row.stage,
                  linkedTransactionId: row.linkedTransactionId,
                ),
              )
              .toList()
            ..sort((a, b) => b.receivedAt.compareTo(a.receivedAt)),
      categories: categoryRows.map((row) => row.name).toList()..sort(),
    );
  }

  Future<void> replaceState(TraceAppState state) {
    return transaction(() async {
      await batch((batch) {
        batch.deleteAll(transactions);
        batch.deleteAll(corrections);
        batch.deleteAll(templates);
        batch.deleteAll(rawSmsEntries);
        batch.deleteAll(categoryEntries);

        batch.insertAll(
          transactions,
          state.transactions
              .map(
                (entry) => TransactionsCompanion.insert(
                  id: entry.id,
                  merchant: entry.merchant,
                  category: entry.category,
                  amount: entry.amount,
                  direction: entry.direction.name,
                  dateLabel: entry.dateLabel,
                  occurredAt: entry.dateTime,
                  accountTag: entry.accountTag,
                  templateId: entry.templateId,
                  smsId: entry.smsId,
                  rawSmsBody: entry.rawSmsBody,
                  sender: entry.sender,
                  isFlagged: Value(entry.isFlagged),
                  isSelfTransfer: Value(entry.isSelfTransfer),
                  personalShareAmount: Value(entry.personalShareAmount),
                  parsedBy: Value(entry.parsedBy),
                ),
              )
              .toList(),
        );
        batch.insertAll(
          corrections,
          state.corrections
              .map(
                (entry) => CorrectionsCompanion.insert(
                  id: entry.id,
                  type: entry.type.name,
                  transactionId: entry.transactionId,
                  label: entry.label,
                  detail: entry.detail,
                  dateLabel: entry.dateLabel,
                  opacity: entry.opacity,
                ),
              )
              .toList(),
        );
        batch.insertAll(
          templates,
          state.templates
              .map(
                (entry) => TemplatesCompanion.insert(
                  id: entry.id,
                  institution: entry.institution,
                  senderPattern: entry.senderPattern,
                  intent: entry.intent.name,
                  accountTag: entry.accountTag,
                  placeholderPattern: entry.placeholderPattern,
                  regexPattern: Value(entry.regexPattern),
                  forcedCategory: Value(entry.forcedCategory),
                  example: Value(entry.example),
                  confidence: Value(entry.confidence),
                  isPreloaded: Value(entry.isPreloaded),
                  isModified: Value(entry.isModified),
                  version: Value(entry.version),
                ),
              )
              .toList(),
        );
        batch.insertAll(
          rawSmsEntries,
          state.rawSms
              .map(
                (entry) => RawSmsEntriesCompanion.insert(
                  id: entry.id,
                  sender: entry.sender,
                  snippet: entry.snippet,
                  body: entry.body,
                  status: entry.status.name,
                  timeLabel: entry.timeLabel,
                  receivedAt: entry.receivedAt,
                  templateId: entry.templateId,
                  stage: entry.stage,
                  linkedTransactionId: entry.linkedTransactionId,
                ),
              )
              .toList(),
        );
        batch.insertAll(
          categoryEntries,
          state.categories
              .map((entry) => CategoryEntriesCompanion.insert(name: entry))
              .toList(),
        );
      });
    });
  }

  Stream<List<TraceTransaction>> watchAllTransactions() {
    return select(transactions).watch().map(
      (rows) =>
          rows
              .map(
                (row) => TraceTransaction(
                  id: row.id,
                  merchant: row.merchant,
                  category: row.category,
                  amount: row.amount,
                  direction: TraceDirection.values.byName(row.direction),
                  dateLabel: row.dateLabel,
                  dateTime: row.occurredAt,
                  accountTag: row.accountTag,
                  templateId: row.templateId,
                  smsId: row.smsId,
                  rawSmsBody: row.rawSmsBody,
                  sender: row.sender,
                  isFlagged: row.isFlagged,
                  isSelfTransfer: row.isSelfTransfer,
                  personalShareAmount: row.personalShareAmount,
                  parsedBy: row.parsedBy,
                ),
              )
              .toList()
            ..sort((a, b) => b.dateTime.compareTo(a.dateTime)),
    );
  }

  Stream<List<TraceCorrection>> watchAllCorrections() {
    return select(corrections).watch().map(
      (rows) => rows
          .map(
            (row) => TraceCorrection(
              id: row.id,
              type: CorrectionType.values.byName(row.type),
              transactionId: row.transactionId,
              label: row.label,
              detail: row.detail,
              dateLabel: row.dateLabel,
              opacity: row.opacity,
            ),
          )
          .toList(),
    );
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'track_app');
  }
}
