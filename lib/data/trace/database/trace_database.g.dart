// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trace_database.dart';

// ignore_for_file: type=lint
class $TransactionsTable extends Transactions
    with TableInfo<$TransactionsTable, Transaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _merchantMeta = const VerificationMeta(
    'merchant',
  );
  @override
  late final GeneratedColumn<String> merchant = GeneratedColumn<String>(
    'merchant',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _directionMeta = const VerificationMeta(
    'direction',
  );
  @override
  late final GeneratedColumn<String> direction = GeneratedColumn<String>(
    'direction',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateLabelMeta = const VerificationMeta(
    'dateLabel',
  );
  @override
  late final GeneratedColumn<String> dateLabel = GeneratedColumn<String>(
    'date_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountTagMeta = const VerificationMeta(
    'accountTag',
  );
  @override
  late final GeneratedColumn<String> accountTag = GeneratedColumn<String>(
    'account_tag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<String> templateId = GeneratedColumn<String>(
    'template_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _smsIdMeta = const VerificationMeta('smsId');
  @override
  late final GeneratedColumn<String> smsId = GeneratedColumn<String>(
    'sms_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rawSmsBodyMeta = const VerificationMeta(
    'rawSmsBody',
  );
  @override
  late final GeneratedColumn<String> rawSmsBody = GeneratedColumn<String>(
    'raw_sms_body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senderMeta = const VerificationMeta('sender');
  @override
  late final GeneratedColumn<String> sender = GeneratedColumn<String>(
    'sender',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isFlaggedMeta = const VerificationMeta(
    'isFlagged',
  );
  @override
  late final GeneratedColumn<bool> isFlagged = GeneratedColumn<bool>(
    'is_flagged',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_flagged" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isSelfTransferMeta = const VerificationMeta(
    'isSelfTransfer',
  );
  @override
  late final GeneratedColumn<bool> isSelfTransfer = GeneratedColumn<bool>(
    'is_self_transfer',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_self_transfer" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _personalShareAmountMeta =
      const VerificationMeta('personalShareAmount');
  @override
  late final GeneratedColumn<int> personalShareAmount = GeneratedColumn<int>(
    'personal_share_amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _parsedByMeta = const VerificationMeta(
    'parsedBy',
  );
  @override
  late final GeneratedColumn<String> parsedBy = GeneratedColumn<String>(
    'parsed_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    merchant,
    category,
    amount,
    direction,
    dateLabel,
    occurredAt,
    accountTag,
    templateId,
    smsId,
    rawSmsBody,
    sender,
    isFlagged,
    isSelfTransfer,
    personalShareAmount,
    parsedBy,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Transaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('merchant')) {
      context.handle(
        _merchantMeta,
        merchant.isAcceptableOrUnknown(data['merchant']!, _merchantMeta),
      );
    } else if (isInserting) {
      context.missing(_merchantMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('direction')) {
      context.handle(
        _directionMeta,
        direction.isAcceptableOrUnknown(data['direction']!, _directionMeta),
      );
    } else if (isInserting) {
      context.missing(_directionMeta);
    }
    if (data.containsKey('date_label')) {
      context.handle(
        _dateLabelMeta,
        dateLabel.isAcceptableOrUnknown(data['date_label']!, _dateLabelMeta),
      );
    } else if (isInserting) {
      context.missing(_dateLabelMeta);
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('account_tag')) {
      context.handle(
        _accountTagMeta,
        accountTag.isAcceptableOrUnknown(data['account_tag']!, _accountTagMeta),
      );
    } else if (isInserting) {
      context.missing(_accountTagMeta);
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    } else if (isInserting) {
      context.missing(_templateIdMeta);
    }
    if (data.containsKey('sms_id')) {
      context.handle(
        _smsIdMeta,
        smsId.isAcceptableOrUnknown(data['sms_id']!, _smsIdMeta),
      );
    } else if (isInserting) {
      context.missing(_smsIdMeta);
    }
    if (data.containsKey('raw_sms_body')) {
      context.handle(
        _rawSmsBodyMeta,
        rawSmsBody.isAcceptableOrUnknown(
          data['raw_sms_body']!,
          _rawSmsBodyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_rawSmsBodyMeta);
    }
    if (data.containsKey('sender')) {
      context.handle(
        _senderMeta,
        sender.isAcceptableOrUnknown(data['sender']!, _senderMeta),
      );
    } else if (isInserting) {
      context.missing(_senderMeta);
    }
    if (data.containsKey('is_flagged')) {
      context.handle(
        _isFlaggedMeta,
        isFlagged.isAcceptableOrUnknown(data['is_flagged']!, _isFlaggedMeta),
      );
    }
    if (data.containsKey('is_self_transfer')) {
      context.handle(
        _isSelfTransferMeta,
        isSelfTransfer.isAcceptableOrUnknown(
          data['is_self_transfer']!,
          _isSelfTransferMeta,
        ),
      );
    }
    if (data.containsKey('personal_share_amount')) {
      context.handle(
        _personalShareAmountMeta,
        personalShareAmount.isAcceptableOrUnknown(
          data['personal_share_amount']!,
          _personalShareAmountMeta,
        ),
      );
    }
    if (data.containsKey('parsed_by')) {
      context.handle(
        _parsedByMeta,
        parsedBy.isAcceptableOrUnknown(data['parsed_by']!, _parsedByMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Transaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Transaction(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      merchant: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}merchant'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      direction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direction'],
      )!,
      dateLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_label'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
      )!,
      accountTag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_tag'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_id'],
      )!,
      smsId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sms_id'],
      )!,
      rawSmsBody: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_sms_body'],
      )!,
      sender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender'],
      )!,
      isFlagged: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_flagged'],
      )!,
      isSelfTransfer: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_self_transfer'],
      )!,
      personalShareAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}personal_share_amount'],
      ),
      parsedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parsed_by'],
      )!,
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }
}

class Transaction extends DataClass implements Insertable<Transaction> {
  final String id;
  final String merchant;
  final String category;
  final int amount;
  final String direction;
  final String dateLabel;
  final DateTime occurredAt;
  final String accountTag;
  final String templateId;
  final String smsId;
  final String rawSmsBody;
  final String sender;
  final bool isFlagged;
  final bool isSelfTransfer;
  final int? personalShareAmount;
  final String parsedBy;
  const Transaction({
    required this.id,
    required this.merchant,
    required this.category,
    required this.amount,
    required this.direction,
    required this.dateLabel,
    required this.occurredAt,
    required this.accountTag,
    required this.templateId,
    required this.smsId,
    required this.rawSmsBody,
    required this.sender,
    required this.isFlagged,
    required this.isSelfTransfer,
    this.personalShareAmount,
    required this.parsedBy,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['merchant'] = Variable<String>(merchant);
    map['category'] = Variable<String>(category);
    map['amount'] = Variable<int>(amount);
    map['direction'] = Variable<String>(direction);
    map['date_label'] = Variable<String>(dateLabel);
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    map['account_tag'] = Variable<String>(accountTag);
    map['template_id'] = Variable<String>(templateId);
    map['sms_id'] = Variable<String>(smsId);
    map['raw_sms_body'] = Variable<String>(rawSmsBody);
    map['sender'] = Variable<String>(sender);
    map['is_flagged'] = Variable<bool>(isFlagged);
    map['is_self_transfer'] = Variable<bool>(isSelfTransfer);
    if (!nullToAbsent || personalShareAmount != null) {
      map['personal_share_amount'] = Variable<int>(personalShareAmount);
    }
    map['parsed_by'] = Variable<String>(parsedBy);
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      merchant: Value(merchant),
      category: Value(category),
      amount: Value(amount),
      direction: Value(direction),
      dateLabel: Value(dateLabel),
      occurredAt: Value(occurredAt),
      accountTag: Value(accountTag),
      templateId: Value(templateId),
      smsId: Value(smsId),
      rawSmsBody: Value(rawSmsBody),
      sender: Value(sender),
      isFlagged: Value(isFlagged),
      isSelfTransfer: Value(isSelfTransfer),
      personalShareAmount: personalShareAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(personalShareAmount),
      parsedBy: Value(parsedBy),
    );
  }

  factory Transaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Transaction(
      id: serializer.fromJson<String>(json['id']),
      merchant: serializer.fromJson<String>(json['merchant']),
      category: serializer.fromJson<String>(json['category']),
      amount: serializer.fromJson<int>(json['amount']),
      direction: serializer.fromJson<String>(json['direction']),
      dateLabel: serializer.fromJson<String>(json['dateLabel']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      accountTag: serializer.fromJson<String>(json['accountTag']),
      templateId: serializer.fromJson<String>(json['templateId']),
      smsId: serializer.fromJson<String>(json['smsId']),
      rawSmsBody: serializer.fromJson<String>(json['rawSmsBody']),
      sender: serializer.fromJson<String>(json['sender']),
      isFlagged: serializer.fromJson<bool>(json['isFlagged']),
      isSelfTransfer: serializer.fromJson<bool>(json['isSelfTransfer']),
      personalShareAmount: serializer.fromJson<int?>(
        json['personalShareAmount'],
      ),
      parsedBy: serializer.fromJson<String>(json['parsedBy']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'merchant': serializer.toJson<String>(merchant),
      'category': serializer.toJson<String>(category),
      'amount': serializer.toJson<int>(amount),
      'direction': serializer.toJson<String>(direction),
      'dateLabel': serializer.toJson<String>(dateLabel),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'accountTag': serializer.toJson<String>(accountTag),
      'templateId': serializer.toJson<String>(templateId),
      'smsId': serializer.toJson<String>(smsId),
      'rawSmsBody': serializer.toJson<String>(rawSmsBody),
      'sender': serializer.toJson<String>(sender),
      'isFlagged': serializer.toJson<bool>(isFlagged),
      'isSelfTransfer': serializer.toJson<bool>(isSelfTransfer),
      'personalShareAmount': serializer.toJson<int?>(personalShareAmount),
      'parsedBy': serializer.toJson<String>(parsedBy),
    };
  }

  Transaction copyWith({
    String? id,
    String? merchant,
    String? category,
    int? amount,
    String? direction,
    String? dateLabel,
    DateTime? occurredAt,
    String? accountTag,
    String? templateId,
    String? smsId,
    String? rawSmsBody,
    String? sender,
    bool? isFlagged,
    bool? isSelfTransfer,
    Value<int?> personalShareAmount = const Value.absent(),
    String? parsedBy,
  }) => Transaction(
    id: id ?? this.id,
    merchant: merchant ?? this.merchant,
    category: category ?? this.category,
    amount: amount ?? this.amount,
    direction: direction ?? this.direction,
    dateLabel: dateLabel ?? this.dateLabel,
    occurredAt: occurredAt ?? this.occurredAt,
    accountTag: accountTag ?? this.accountTag,
    templateId: templateId ?? this.templateId,
    smsId: smsId ?? this.smsId,
    rawSmsBody: rawSmsBody ?? this.rawSmsBody,
    sender: sender ?? this.sender,
    isFlagged: isFlagged ?? this.isFlagged,
    isSelfTransfer: isSelfTransfer ?? this.isSelfTransfer,
    personalShareAmount: personalShareAmount.present
        ? personalShareAmount.value
        : this.personalShareAmount,
    parsedBy: parsedBy ?? this.parsedBy,
  );
  Transaction copyWithCompanion(TransactionsCompanion data) {
    return Transaction(
      id: data.id.present ? data.id.value : this.id,
      merchant: data.merchant.present ? data.merchant.value : this.merchant,
      category: data.category.present ? data.category.value : this.category,
      amount: data.amount.present ? data.amount.value : this.amount,
      direction: data.direction.present ? data.direction.value : this.direction,
      dateLabel: data.dateLabel.present ? data.dateLabel.value : this.dateLabel,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      accountTag: data.accountTag.present
          ? data.accountTag.value
          : this.accountTag,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      smsId: data.smsId.present ? data.smsId.value : this.smsId,
      rawSmsBody: data.rawSmsBody.present
          ? data.rawSmsBody.value
          : this.rawSmsBody,
      sender: data.sender.present ? data.sender.value : this.sender,
      isFlagged: data.isFlagged.present ? data.isFlagged.value : this.isFlagged,
      isSelfTransfer: data.isSelfTransfer.present
          ? data.isSelfTransfer.value
          : this.isSelfTransfer,
      personalShareAmount: data.personalShareAmount.present
          ? data.personalShareAmount.value
          : this.personalShareAmount,
      parsedBy: data.parsedBy.present ? data.parsedBy.value : this.parsedBy,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Transaction(')
          ..write('id: $id, ')
          ..write('merchant: $merchant, ')
          ..write('category: $category, ')
          ..write('amount: $amount, ')
          ..write('direction: $direction, ')
          ..write('dateLabel: $dateLabel, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('accountTag: $accountTag, ')
          ..write('templateId: $templateId, ')
          ..write('smsId: $smsId, ')
          ..write('rawSmsBody: $rawSmsBody, ')
          ..write('sender: $sender, ')
          ..write('isFlagged: $isFlagged, ')
          ..write('isSelfTransfer: $isSelfTransfer, ')
          ..write('personalShareAmount: $personalShareAmount, ')
          ..write('parsedBy: $parsedBy')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    merchant,
    category,
    amount,
    direction,
    dateLabel,
    occurredAt,
    accountTag,
    templateId,
    smsId,
    rawSmsBody,
    sender,
    isFlagged,
    isSelfTransfer,
    personalShareAmount,
    parsedBy,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Transaction &&
          other.id == this.id &&
          other.merchant == this.merchant &&
          other.category == this.category &&
          other.amount == this.amount &&
          other.direction == this.direction &&
          other.dateLabel == this.dateLabel &&
          other.occurredAt == this.occurredAt &&
          other.accountTag == this.accountTag &&
          other.templateId == this.templateId &&
          other.smsId == this.smsId &&
          other.rawSmsBody == this.rawSmsBody &&
          other.sender == this.sender &&
          other.isFlagged == this.isFlagged &&
          other.isSelfTransfer == this.isSelfTransfer &&
          other.personalShareAmount == this.personalShareAmount &&
          other.parsedBy == this.parsedBy);
}

class TransactionsCompanion extends UpdateCompanion<Transaction> {
  final Value<String> id;
  final Value<String> merchant;
  final Value<String> category;
  final Value<int> amount;
  final Value<String> direction;
  final Value<String> dateLabel;
  final Value<DateTime> occurredAt;
  final Value<String> accountTag;
  final Value<String> templateId;
  final Value<String> smsId;
  final Value<String> rawSmsBody;
  final Value<String> sender;
  final Value<bool> isFlagged;
  final Value<bool> isSelfTransfer;
  final Value<int?> personalShareAmount;
  final Value<String> parsedBy;
  final Value<int> rowid;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.merchant = const Value.absent(),
    this.category = const Value.absent(),
    this.amount = const Value.absent(),
    this.direction = const Value.absent(),
    this.dateLabel = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.accountTag = const Value.absent(),
    this.templateId = const Value.absent(),
    this.smsId = const Value.absent(),
    this.rawSmsBody = const Value.absent(),
    this.sender = const Value.absent(),
    this.isFlagged = const Value.absent(),
    this.isSelfTransfer = const Value.absent(),
    this.personalShareAmount = const Value.absent(),
    this.parsedBy = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionsCompanion.insert({
    required String id,
    required String merchant,
    required String category,
    required int amount,
    required String direction,
    required String dateLabel,
    required DateTime occurredAt,
    required String accountTag,
    required String templateId,
    required String smsId,
    required String rawSmsBody,
    required String sender,
    this.isFlagged = const Value.absent(),
    this.isSelfTransfer = const Value.absent(),
    this.personalShareAmount = const Value.absent(),
    this.parsedBy = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       merchant = Value(merchant),
       category = Value(category),
       amount = Value(amount),
       direction = Value(direction),
       dateLabel = Value(dateLabel),
       occurredAt = Value(occurredAt),
       accountTag = Value(accountTag),
       templateId = Value(templateId),
       smsId = Value(smsId),
       rawSmsBody = Value(rawSmsBody),
       sender = Value(sender);
  static Insertable<Transaction> custom({
    Expression<String>? id,
    Expression<String>? merchant,
    Expression<String>? category,
    Expression<int>? amount,
    Expression<String>? direction,
    Expression<String>? dateLabel,
    Expression<DateTime>? occurredAt,
    Expression<String>? accountTag,
    Expression<String>? templateId,
    Expression<String>? smsId,
    Expression<String>? rawSmsBody,
    Expression<String>? sender,
    Expression<bool>? isFlagged,
    Expression<bool>? isSelfTransfer,
    Expression<int>? personalShareAmount,
    Expression<String>? parsedBy,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (merchant != null) 'merchant': merchant,
      if (category != null) 'category': category,
      if (amount != null) 'amount': amount,
      if (direction != null) 'direction': direction,
      if (dateLabel != null) 'date_label': dateLabel,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (accountTag != null) 'account_tag': accountTag,
      if (templateId != null) 'template_id': templateId,
      if (smsId != null) 'sms_id': smsId,
      if (rawSmsBody != null) 'raw_sms_body': rawSmsBody,
      if (sender != null) 'sender': sender,
      if (isFlagged != null) 'is_flagged': isFlagged,
      if (isSelfTransfer != null) 'is_self_transfer': isSelfTransfer,
      if (personalShareAmount != null)
        'personal_share_amount': personalShareAmount,
      if (parsedBy != null) 'parsed_by': parsedBy,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionsCompanion copyWith({
    Value<String>? id,
    Value<String>? merchant,
    Value<String>? category,
    Value<int>? amount,
    Value<String>? direction,
    Value<String>? dateLabel,
    Value<DateTime>? occurredAt,
    Value<String>? accountTag,
    Value<String>? templateId,
    Value<String>? smsId,
    Value<String>? rawSmsBody,
    Value<String>? sender,
    Value<bool>? isFlagged,
    Value<bool>? isSelfTransfer,
    Value<int?>? personalShareAmount,
    Value<String>? parsedBy,
    Value<int>? rowid,
  }) {
    return TransactionsCompanion(
      id: id ?? this.id,
      merchant: merchant ?? this.merchant,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      direction: direction ?? this.direction,
      dateLabel: dateLabel ?? this.dateLabel,
      occurredAt: occurredAt ?? this.occurredAt,
      accountTag: accountTag ?? this.accountTag,
      templateId: templateId ?? this.templateId,
      smsId: smsId ?? this.smsId,
      rawSmsBody: rawSmsBody ?? this.rawSmsBody,
      sender: sender ?? this.sender,
      isFlagged: isFlagged ?? this.isFlagged,
      isSelfTransfer: isSelfTransfer ?? this.isSelfTransfer,
      personalShareAmount: personalShareAmount ?? this.personalShareAmount,
      parsedBy: parsedBy ?? this.parsedBy,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (merchant.present) {
      map['merchant'] = Variable<String>(merchant.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (dateLabel.present) {
      map['date_label'] = Variable<String>(dateLabel.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (accountTag.present) {
      map['account_tag'] = Variable<String>(accountTag.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<String>(templateId.value);
    }
    if (smsId.present) {
      map['sms_id'] = Variable<String>(smsId.value);
    }
    if (rawSmsBody.present) {
      map['raw_sms_body'] = Variable<String>(rawSmsBody.value);
    }
    if (sender.present) {
      map['sender'] = Variable<String>(sender.value);
    }
    if (isFlagged.present) {
      map['is_flagged'] = Variable<bool>(isFlagged.value);
    }
    if (isSelfTransfer.present) {
      map['is_self_transfer'] = Variable<bool>(isSelfTransfer.value);
    }
    if (personalShareAmount.present) {
      map['personal_share_amount'] = Variable<int>(personalShareAmount.value);
    }
    if (parsedBy.present) {
      map['parsed_by'] = Variable<String>(parsedBy.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('merchant: $merchant, ')
          ..write('category: $category, ')
          ..write('amount: $amount, ')
          ..write('direction: $direction, ')
          ..write('dateLabel: $dateLabel, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('accountTag: $accountTag, ')
          ..write('templateId: $templateId, ')
          ..write('smsId: $smsId, ')
          ..write('rawSmsBody: $rawSmsBody, ')
          ..write('sender: $sender, ')
          ..write('isFlagged: $isFlagged, ')
          ..write('isSelfTransfer: $isSelfTransfer, ')
          ..write('personalShareAmount: $personalShareAmount, ')
          ..write('parsedBy: $parsedBy, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CorrectionsTable extends Corrections
    with TableInfo<$CorrectionsTable, Correction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CorrectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  @override
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateLabelMeta = const VerificationMeta(
    'dateLabel',
  );
  @override
  late final GeneratedColumn<String> dateLabel = GeneratedColumn<String>(
    'date_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opacityMeta = const VerificationMeta(
    'opacity',
  );
  @override
  late final GeneratedColumn<double> opacity = GeneratedColumn<double>(
    'opacity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    transactionId,
    label,
    detail,
    dateLabel,
    opacity,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'corrections';
  @override
  VerificationContext validateIntegrity(
    Insertable<Correction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    } else if (isInserting) {
      context.missing(_detailMeta);
    }
    if (data.containsKey('date_label')) {
      context.handle(
        _dateLabelMeta,
        dateLabel.isAcceptableOrUnknown(data['date_label']!, _dateLabelMeta),
      );
    } else if (isInserting) {
      context.missing(_dateLabelMeta);
    }
    if (data.containsKey('opacity')) {
      context.handle(
        _opacityMeta,
        opacity.isAcceptableOrUnknown(data['opacity']!, _opacityMeta),
      );
    } else if (isInserting) {
      context.missing(_opacityMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Correction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Correction(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transaction_id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      )!,
      dateLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_label'],
      )!,
      opacity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}opacity'],
      )!,
    );
  }

  @override
  $CorrectionsTable createAlias(String alias) {
    return $CorrectionsTable(attachedDatabase, alias);
  }
}

class Correction extends DataClass implements Insertable<Correction> {
  final String id;
  final String type;
  final String transactionId;
  final String label;
  final String detail;
  final String dateLabel;
  final double opacity;
  const Correction({
    required this.id,
    required this.type,
    required this.transactionId,
    required this.label,
    required this.detail,
    required this.dateLabel,
    required this.opacity,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['type'] = Variable<String>(type);
    map['transaction_id'] = Variable<String>(transactionId);
    map['label'] = Variable<String>(label);
    map['detail'] = Variable<String>(detail);
    map['date_label'] = Variable<String>(dateLabel);
    map['opacity'] = Variable<double>(opacity);
    return map;
  }

  CorrectionsCompanion toCompanion(bool nullToAbsent) {
    return CorrectionsCompanion(
      id: Value(id),
      type: Value(type),
      transactionId: Value(transactionId),
      label: Value(label),
      detail: Value(detail),
      dateLabel: Value(dateLabel),
      opacity: Value(opacity),
    );
  }

  factory Correction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Correction(
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      transactionId: serializer.fromJson<String>(json['transactionId']),
      label: serializer.fromJson<String>(json['label']),
      detail: serializer.fromJson<String>(json['detail']),
      dateLabel: serializer.fromJson<String>(json['dateLabel']),
      opacity: serializer.fromJson<double>(json['opacity']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(type),
      'transactionId': serializer.toJson<String>(transactionId),
      'label': serializer.toJson<String>(label),
      'detail': serializer.toJson<String>(detail),
      'dateLabel': serializer.toJson<String>(dateLabel),
      'opacity': serializer.toJson<double>(opacity),
    };
  }

  Correction copyWith({
    String? id,
    String? type,
    String? transactionId,
    String? label,
    String? detail,
    String? dateLabel,
    double? opacity,
  }) => Correction(
    id: id ?? this.id,
    type: type ?? this.type,
    transactionId: transactionId ?? this.transactionId,
    label: label ?? this.label,
    detail: detail ?? this.detail,
    dateLabel: dateLabel ?? this.dateLabel,
    opacity: opacity ?? this.opacity,
  );
  Correction copyWithCompanion(CorrectionsCompanion data) {
    return Correction(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      label: data.label.present ? data.label.value : this.label,
      detail: data.detail.present ? data.detail.value : this.detail,
      dateLabel: data.dateLabel.present ? data.dateLabel.value : this.dateLabel,
      opacity: data.opacity.present ? data.opacity.value : this.opacity,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Correction(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('transactionId: $transactionId, ')
          ..write('label: $label, ')
          ..write('detail: $detail, ')
          ..write('dateLabel: $dateLabel, ')
          ..write('opacity: $opacity')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, type, transactionId, label, detail, dateLabel, opacity);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Correction &&
          other.id == this.id &&
          other.type == this.type &&
          other.transactionId == this.transactionId &&
          other.label == this.label &&
          other.detail == this.detail &&
          other.dateLabel == this.dateLabel &&
          other.opacity == this.opacity);
}

class CorrectionsCompanion extends UpdateCompanion<Correction> {
  final Value<String> id;
  final Value<String> type;
  final Value<String> transactionId;
  final Value<String> label;
  final Value<String> detail;
  final Value<String> dateLabel;
  final Value<double> opacity;
  final Value<int> rowid;
  const CorrectionsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.label = const Value.absent(),
    this.detail = const Value.absent(),
    this.dateLabel = const Value.absent(),
    this.opacity = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CorrectionsCompanion.insert({
    required String id,
    required String type,
    required String transactionId,
    required String label,
    required String detail,
    required String dateLabel,
    required double opacity,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       type = Value(type),
       transactionId = Value(transactionId),
       label = Value(label),
       detail = Value(detail),
       dateLabel = Value(dateLabel),
       opacity = Value(opacity);
  static Insertable<Correction> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<String>? transactionId,
    Expression<String>? label,
    Expression<String>? detail,
    Expression<String>? dateLabel,
    Expression<double>? opacity,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (transactionId != null) 'transaction_id': transactionId,
      if (label != null) 'label': label,
      if (detail != null) 'detail': detail,
      if (dateLabel != null) 'date_label': dateLabel,
      if (opacity != null) 'opacity': opacity,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CorrectionsCompanion copyWith({
    Value<String>? id,
    Value<String>? type,
    Value<String>? transactionId,
    Value<String>? label,
    Value<String>? detail,
    Value<String>? dateLabel,
    Value<double>? opacity,
    Value<int>? rowid,
  }) {
    return CorrectionsCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      transactionId: transactionId ?? this.transactionId,
      label: label ?? this.label,
      detail: detail ?? this.detail,
      dateLabel: dateLabel ?? this.dateLabel,
      opacity: opacity ?? this.opacity,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (dateLabel.present) {
      map['date_label'] = Variable<String>(dateLabel.value);
    }
    if (opacity.present) {
      map['opacity'] = Variable<double>(opacity.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CorrectionsCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('transactionId: $transactionId, ')
          ..write('label: $label, ')
          ..write('detail: $detail, ')
          ..write('dateLabel: $dateLabel, ')
          ..write('opacity: $opacity, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TemplatesTable extends Templates
    with TableInfo<$TemplatesTable, Template> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TemplatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _institutionMeta = const VerificationMeta(
    'institution',
  );
  @override
  late final GeneratedColumn<String> institution = GeneratedColumn<String>(
    'institution',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senderPatternMeta = const VerificationMeta(
    'senderPattern',
  );
  @override
  late final GeneratedColumn<String> senderPattern = GeneratedColumn<String>(
    'sender_pattern',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intentMeta = const VerificationMeta('intent');
  @override
  late final GeneratedColumn<String> intent = GeneratedColumn<String>(
    'intent',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountTagMeta = const VerificationMeta(
    'accountTag',
  );
  @override
  late final GeneratedColumn<String> accountTag = GeneratedColumn<String>(
    'account_tag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _placeholderPatternMeta =
      const VerificationMeta('placeholderPattern');
  @override
  late final GeneratedColumn<String> placeholderPattern =
      GeneratedColumn<String>(
        'placeholder_pattern',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _regexPatternMeta = const VerificationMeta(
    'regexPattern',
  );
  @override
  late final GeneratedColumn<String> regexPattern = GeneratedColumn<String>(
    'regex_pattern',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _forcedCategoryMeta = const VerificationMeta(
    'forcedCategory',
  );
  @override
  late final GeneratedColumn<String> forcedCategory = GeneratedColumn<String>(
    'forced_category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exampleMeta = const VerificationMeta(
    'example',
  );
  @override
  late final GeneratedColumn<String> example = GeneratedColumn<String>(
    'example',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<String> confidence = GeneratedColumn<String>(
    'confidence',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isPreloadedMeta = const VerificationMeta(
    'isPreloaded',
  );
  @override
  late final GeneratedColumn<bool> isPreloaded = GeneratedColumn<bool>(
    'is_preloaded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_preloaded" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _isModifiedMeta = const VerificationMeta(
    'isModified',
  );
  @override
  late final GeneratedColumn<bool> isModified = GeneratedColumn<bool>(
    'is_modified',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_modified" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    institution,
    senderPattern,
    intent,
    accountTag,
    placeholderPattern,
    regexPattern,
    forcedCategory,
    example,
    confidence,
    isPreloaded,
    isModified,
    version,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'templates';
  @override
  VerificationContext validateIntegrity(
    Insertable<Template> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('institution')) {
      context.handle(
        _institutionMeta,
        institution.isAcceptableOrUnknown(
          data['institution']!,
          _institutionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_institutionMeta);
    }
    if (data.containsKey('sender_pattern')) {
      context.handle(
        _senderPatternMeta,
        senderPattern.isAcceptableOrUnknown(
          data['sender_pattern']!,
          _senderPatternMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_senderPatternMeta);
    }
    if (data.containsKey('intent')) {
      context.handle(
        _intentMeta,
        intent.isAcceptableOrUnknown(data['intent']!, _intentMeta),
      );
    } else if (isInserting) {
      context.missing(_intentMeta);
    }
    if (data.containsKey('account_tag')) {
      context.handle(
        _accountTagMeta,
        accountTag.isAcceptableOrUnknown(data['account_tag']!, _accountTagMeta),
      );
    } else if (isInserting) {
      context.missing(_accountTagMeta);
    }
    if (data.containsKey('placeholder_pattern')) {
      context.handle(
        _placeholderPatternMeta,
        placeholderPattern.isAcceptableOrUnknown(
          data['placeholder_pattern']!,
          _placeholderPatternMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_placeholderPatternMeta);
    }
    if (data.containsKey('regex_pattern')) {
      context.handle(
        _regexPatternMeta,
        regexPattern.isAcceptableOrUnknown(
          data['regex_pattern']!,
          _regexPatternMeta,
        ),
      );
    }
    if (data.containsKey('forced_category')) {
      context.handle(
        _forcedCategoryMeta,
        forcedCategory.isAcceptableOrUnknown(
          data['forced_category']!,
          _forcedCategoryMeta,
        ),
      );
    }
    if (data.containsKey('example')) {
      context.handle(
        _exampleMeta,
        example.isAcceptableOrUnknown(data['example']!, _exampleMeta),
      );
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    }
    if (data.containsKey('is_preloaded')) {
      context.handle(
        _isPreloadedMeta,
        isPreloaded.isAcceptableOrUnknown(
          data['is_preloaded']!,
          _isPreloadedMeta,
        ),
      );
    }
    if (data.containsKey('is_modified')) {
      context.handle(
        _isModifiedMeta,
        isModified.isAcceptableOrUnknown(data['is_modified']!, _isModifiedMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Template map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Template(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      institution: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}institution'],
      )!,
      senderPattern: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender_pattern'],
      )!,
      intent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}intent'],
      )!,
      accountTag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_tag'],
      )!,
      placeholderPattern: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}placeholder_pattern'],
      )!,
      regexPattern: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}regex_pattern'],
      ),
      forcedCategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}forced_category'],
      ),
      example: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example'],
      ),
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}confidence'],
      ),
      isPreloaded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_preloaded'],
      )!,
      isModified: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_modified'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
    );
  }

  @override
  $TemplatesTable createAlias(String alias) {
    return $TemplatesTable(attachedDatabase, alias);
  }
}

class Template extends DataClass implements Insertable<Template> {
  final String id;
  final String institution;
  final String senderPattern;
  final String intent;
  final String accountTag;
  final String placeholderPattern;
  final String? regexPattern;
  final String? forcedCategory;
  final String? example;
  final String? confidence;
  final bool isPreloaded;
  final bool isModified;
  final int version;
  const Template({
    required this.id,
    required this.institution,
    required this.senderPattern,
    required this.intent,
    required this.accountTag,
    required this.placeholderPattern,
    this.regexPattern,
    this.forcedCategory,
    this.example,
    this.confidence,
    required this.isPreloaded,
    required this.isModified,
    required this.version,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['institution'] = Variable<String>(institution);
    map['sender_pattern'] = Variable<String>(senderPattern);
    map['intent'] = Variable<String>(intent);
    map['account_tag'] = Variable<String>(accountTag);
    map['placeholder_pattern'] = Variable<String>(placeholderPattern);
    if (!nullToAbsent || regexPattern != null) {
      map['regex_pattern'] = Variable<String>(regexPattern);
    }
    if (!nullToAbsent || forcedCategory != null) {
      map['forced_category'] = Variable<String>(forcedCategory);
    }
    if (!nullToAbsent || example != null) {
      map['example'] = Variable<String>(example);
    }
    if (!nullToAbsent || confidence != null) {
      map['confidence'] = Variable<String>(confidence);
    }
    map['is_preloaded'] = Variable<bool>(isPreloaded);
    map['is_modified'] = Variable<bool>(isModified);
    map['version'] = Variable<int>(version);
    return map;
  }

  TemplatesCompanion toCompanion(bool nullToAbsent) {
    return TemplatesCompanion(
      id: Value(id),
      institution: Value(institution),
      senderPattern: Value(senderPattern),
      intent: Value(intent),
      accountTag: Value(accountTag),
      placeholderPattern: Value(placeholderPattern),
      regexPattern: regexPattern == null && nullToAbsent
          ? const Value.absent()
          : Value(regexPattern),
      forcedCategory: forcedCategory == null && nullToAbsent
          ? const Value.absent()
          : Value(forcedCategory),
      example: example == null && nullToAbsent
          ? const Value.absent()
          : Value(example),
      confidence: confidence == null && nullToAbsent
          ? const Value.absent()
          : Value(confidence),
      isPreloaded: Value(isPreloaded),
      isModified: Value(isModified),
      version: Value(version),
    );
  }

  factory Template.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Template(
      id: serializer.fromJson<String>(json['id']),
      institution: serializer.fromJson<String>(json['institution']),
      senderPattern: serializer.fromJson<String>(json['senderPattern']),
      intent: serializer.fromJson<String>(json['intent']),
      accountTag: serializer.fromJson<String>(json['accountTag']),
      placeholderPattern: serializer.fromJson<String>(
        json['placeholderPattern'],
      ),
      regexPattern: serializer.fromJson<String?>(json['regexPattern']),
      forcedCategory: serializer.fromJson<String?>(json['forcedCategory']),
      example: serializer.fromJson<String?>(json['example']),
      confidence: serializer.fromJson<String?>(json['confidence']),
      isPreloaded: serializer.fromJson<bool>(json['isPreloaded']),
      isModified: serializer.fromJson<bool>(json['isModified']),
      version: serializer.fromJson<int>(json['version']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'institution': serializer.toJson<String>(institution),
      'senderPattern': serializer.toJson<String>(senderPattern),
      'intent': serializer.toJson<String>(intent),
      'accountTag': serializer.toJson<String>(accountTag),
      'placeholderPattern': serializer.toJson<String>(placeholderPattern),
      'regexPattern': serializer.toJson<String?>(regexPattern),
      'forcedCategory': serializer.toJson<String?>(forcedCategory),
      'example': serializer.toJson<String?>(example),
      'confidence': serializer.toJson<String?>(confidence),
      'isPreloaded': serializer.toJson<bool>(isPreloaded),
      'isModified': serializer.toJson<bool>(isModified),
      'version': serializer.toJson<int>(version),
    };
  }

  Template copyWith({
    String? id,
    String? institution,
    String? senderPattern,
    String? intent,
    String? accountTag,
    String? placeholderPattern,
    Value<String?> regexPattern = const Value.absent(),
    Value<String?> forcedCategory = const Value.absent(),
    Value<String?> example = const Value.absent(),
    Value<String?> confidence = const Value.absent(),
    bool? isPreloaded,
    bool? isModified,
    int? version,
  }) => Template(
    id: id ?? this.id,
    institution: institution ?? this.institution,
    senderPattern: senderPattern ?? this.senderPattern,
    intent: intent ?? this.intent,
    accountTag: accountTag ?? this.accountTag,
    placeholderPattern: placeholderPattern ?? this.placeholderPattern,
    regexPattern: regexPattern.present ? regexPattern.value : this.regexPattern,
    forcedCategory: forcedCategory.present
        ? forcedCategory.value
        : this.forcedCategory,
    example: example.present ? example.value : this.example,
    confidence: confidence.present ? confidence.value : this.confidence,
    isPreloaded: isPreloaded ?? this.isPreloaded,
    isModified: isModified ?? this.isModified,
    version: version ?? this.version,
  );
  Template copyWithCompanion(TemplatesCompanion data) {
    return Template(
      id: data.id.present ? data.id.value : this.id,
      institution: data.institution.present
          ? data.institution.value
          : this.institution,
      senderPattern: data.senderPattern.present
          ? data.senderPattern.value
          : this.senderPattern,
      intent: data.intent.present ? data.intent.value : this.intent,
      accountTag: data.accountTag.present
          ? data.accountTag.value
          : this.accountTag,
      placeholderPattern: data.placeholderPattern.present
          ? data.placeholderPattern.value
          : this.placeholderPattern,
      regexPattern: data.regexPattern.present
          ? data.regexPattern.value
          : this.regexPattern,
      forcedCategory: data.forcedCategory.present
          ? data.forcedCategory.value
          : this.forcedCategory,
      example: data.example.present ? data.example.value : this.example,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      isPreloaded: data.isPreloaded.present
          ? data.isPreloaded.value
          : this.isPreloaded,
      isModified: data.isModified.present
          ? data.isModified.value
          : this.isModified,
      version: data.version.present ? data.version.value : this.version,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Template(')
          ..write('id: $id, ')
          ..write('institution: $institution, ')
          ..write('senderPattern: $senderPattern, ')
          ..write('intent: $intent, ')
          ..write('accountTag: $accountTag, ')
          ..write('placeholderPattern: $placeholderPattern, ')
          ..write('regexPattern: $regexPattern, ')
          ..write('forcedCategory: $forcedCategory, ')
          ..write('example: $example, ')
          ..write('confidence: $confidence, ')
          ..write('isPreloaded: $isPreloaded, ')
          ..write('isModified: $isModified, ')
          ..write('version: $version')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    institution,
    senderPattern,
    intent,
    accountTag,
    placeholderPattern,
    regexPattern,
    forcedCategory,
    example,
    confidence,
    isPreloaded,
    isModified,
    version,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Template &&
          other.id == this.id &&
          other.institution == this.institution &&
          other.senderPattern == this.senderPattern &&
          other.intent == this.intent &&
          other.accountTag == this.accountTag &&
          other.placeholderPattern == this.placeholderPattern &&
          other.regexPattern == this.regexPattern &&
          other.forcedCategory == this.forcedCategory &&
          other.example == this.example &&
          other.confidence == this.confidence &&
          other.isPreloaded == this.isPreloaded &&
          other.isModified == this.isModified &&
          other.version == this.version);
}

class TemplatesCompanion extends UpdateCompanion<Template> {
  final Value<String> id;
  final Value<String> institution;
  final Value<String> senderPattern;
  final Value<String> intent;
  final Value<String> accountTag;
  final Value<String> placeholderPattern;
  final Value<String?> regexPattern;
  final Value<String?> forcedCategory;
  final Value<String?> example;
  final Value<String?> confidence;
  final Value<bool> isPreloaded;
  final Value<bool> isModified;
  final Value<int> version;
  final Value<int> rowid;
  const TemplatesCompanion({
    this.id = const Value.absent(),
    this.institution = const Value.absent(),
    this.senderPattern = const Value.absent(),
    this.intent = const Value.absent(),
    this.accountTag = const Value.absent(),
    this.placeholderPattern = const Value.absent(),
    this.regexPattern = const Value.absent(),
    this.forcedCategory = const Value.absent(),
    this.example = const Value.absent(),
    this.confidence = const Value.absent(),
    this.isPreloaded = const Value.absent(),
    this.isModified = const Value.absent(),
    this.version = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TemplatesCompanion.insert({
    required String id,
    required String institution,
    required String senderPattern,
    required String intent,
    required String accountTag,
    required String placeholderPattern,
    this.regexPattern = const Value.absent(),
    this.forcedCategory = const Value.absent(),
    this.example = const Value.absent(),
    this.confidence = const Value.absent(),
    this.isPreloaded = const Value.absent(),
    this.isModified = const Value.absent(),
    this.version = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       institution = Value(institution),
       senderPattern = Value(senderPattern),
       intent = Value(intent),
       accountTag = Value(accountTag),
       placeholderPattern = Value(placeholderPattern);
  static Insertable<Template> custom({
    Expression<String>? id,
    Expression<String>? institution,
    Expression<String>? senderPattern,
    Expression<String>? intent,
    Expression<String>? accountTag,
    Expression<String>? placeholderPattern,
    Expression<String>? regexPattern,
    Expression<String>? forcedCategory,
    Expression<String>? example,
    Expression<String>? confidence,
    Expression<bool>? isPreloaded,
    Expression<bool>? isModified,
    Expression<int>? version,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (institution != null) 'institution': institution,
      if (senderPattern != null) 'sender_pattern': senderPattern,
      if (intent != null) 'intent': intent,
      if (accountTag != null) 'account_tag': accountTag,
      if (placeholderPattern != null) 'placeholder_pattern': placeholderPattern,
      if (regexPattern != null) 'regex_pattern': regexPattern,
      if (forcedCategory != null) 'forced_category': forcedCategory,
      if (example != null) 'example': example,
      if (confidence != null) 'confidence': confidence,
      if (isPreloaded != null) 'is_preloaded': isPreloaded,
      if (isModified != null) 'is_modified': isModified,
      if (version != null) 'version': version,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TemplatesCompanion copyWith({
    Value<String>? id,
    Value<String>? institution,
    Value<String>? senderPattern,
    Value<String>? intent,
    Value<String>? accountTag,
    Value<String>? placeholderPattern,
    Value<String?>? regexPattern,
    Value<String?>? forcedCategory,
    Value<String?>? example,
    Value<String?>? confidence,
    Value<bool>? isPreloaded,
    Value<bool>? isModified,
    Value<int>? version,
    Value<int>? rowid,
  }) {
    return TemplatesCompanion(
      id: id ?? this.id,
      institution: institution ?? this.institution,
      senderPattern: senderPattern ?? this.senderPattern,
      intent: intent ?? this.intent,
      accountTag: accountTag ?? this.accountTag,
      placeholderPattern: placeholderPattern ?? this.placeholderPattern,
      regexPattern: regexPattern ?? this.regexPattern,
      forcedCategory: forcedCategory ?? this.forcedCategory,
      example: example ?? this.example,
      confidence: confidence ?? this.confidence,
      isPreloaded: isPreloaded ?? this.isPreloaded,
      isModified: isModified ?? this.isModified,
      version: version ?? this.version,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (institution.present) {
      map['institution'] = Variable<String>(institution.value);
    }
    if (senderPattern.present) {
      map['sender_pattern'] = Variable<String>(senderPattern.value);
    }
    if (intent.present) {
      map['intent'] = Variable<String>(intent.value);
    }
    if (accountTag.present) {
      map['account_tag'] = Variable<String>(accountTag.value);
    }
    if (placeholderPattern.present) {
      map['placeholder_pattern'] = Variable<String>(placeholderPattern.value);
    }
    if (regexPattern.present) {
      map['regex_pattern'] = Variable<String>(regexPattern.value);
    }
    if (forcedCategory.present) {
      map['forced_category'] = Variable<String>(forcedCategory.value);
    }
    if (example.present) {
      map['example'] = Variable<String>(example.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<String>(confidence.value);
    }
    if (isPreloaded.present) {
      map['is_preloaded'] = Variable<bool>(isPreloaded.value);
    }
    if (isModified.present) {
      map['is_modified'] = Variable<bool>(isModified.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TemplatesCompanion(')
          ..write('id: $id, ')
          ..write('institution: $institution, ')
          ..write('senderPattern: $senderPattern, ')
          ..write('intent: $intent, ')
          ..write('accountTag: $accountTag, ')
          ..write('placeholderPattern: $placeholderPattern, ')
          ..write('regexPattern: $regexPattern, ')
          ..write('forcedCategory: $forcedCategory, ')
          ..write('example: $example, ')
          ..write('confidence: $confidence, ')
          ..write('isPreloaded: $isPreloaded, ')
          ..write('isModified: $isModified, ')
          ..write('version: $version, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RawSmsEntriesTable extends RawSmsEntries
    with TableInfo<$RawSmsEntriesTable, RawSmsEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RawSmsEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senderMeta = const VerificationMeta('sender');
  @override
  late final GeneratedColumn<String> sender = GeneratedColumn<String>(
    'sender',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _snippetMeta = const VerificationMeta(
    'snippet',
  );
  @override
  late final GeneratedColumn<String> snippet = GeneratedColumn<String>(
    'snippet',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timeLabelMeta = const VerificationMeta(
    'timeLabel',
  );
  @override
  late final GeneratedColumn<String> timeLabel = GeneratedColumn<String>(
    'time_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receivedAtMeta = const VerificationMeta(
    'receivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> receivedAt = GeneratedColumn<DateTime>(
    'received_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<String> templateId = GeneratedColumn<String>(
    'template_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stageMeta = const VerificationMeta('stage');
  @override
  late final GeneratedColumn<String> stage = GeneratedColumn<String>(
    'stage',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _linkedTransactionIdMeta =
      const VerificationMeta('linkedTransactionId');
  @override
  late final GeneratedColumn<String> linkedTransactionId =
      GeneratedColumn<String>(
        'linked_transaction_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sender,
    snippet,
    body,
    status,
    timeLabel,
    receivedAt,
    templateId,
    stage,
    linkedTransactionId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'raw_sms_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<RawSmsEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sender')) {
      context.handle(
        _senderMeta,
        sender.isAcceptableOrUnknown(data['sender']!, _senderMeta),
      );
    } else if (isInserting) {
      context.missing(_senderMeta);
    }
    if (data.containsKey('snippet')) {
      context.handle(
        _snippetMeta,
        snippet.isAcceptableOrUnknown(data['snippet']!, _snippetMeta),
      );
    } else if (isInserting) {
      context.missing(_snippetMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('time_label')) {
      context.handle(
        _timeLabelMeta,
        timeLabel.isAcceptableOrUnknown(data['time_label']!, _timeLabelMeta),
      );
    } else if (isInserting) {
      context.missing(_timeLabelMeta);
    }
    if (data.containsKey('received_at')) {
      context.handle(
        _receivedAtMeta,
        receivedAt.isAcceptableOrUnknown(data['received_at']!, _receivedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_receivedAtMeta);
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    } else if (isInserting) {
      context.missing(_templateIdMeta);
    }
    if (data.containsKey('stage')) {
      context.handle(
        _stageMeta,
        stage.isAcceptableOrUnknown(data['stage']!, _stageMeta),
      );
    } else if (isInserting) {
      context.missing(_stageMeta);
    }
    if (data.containsKey('linked_transaction_id')) {
      context.handle(
        _linkedTransactionIdMeta,
        linkedTransactionId.isAcceptableOrUnknown(
          data['linked_transaction_id']!,
          _linkedTransactionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_linkedTransactionIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RawSmsEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RawSmsEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender'],
      )!,
      snippet: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}snippet'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      timeLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_label'],
      )!,
      receivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}received_at'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_id'],
      )!,
      stage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stage'],
      )!,
      linkedTransactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_transaction_id'],
      )!,
    );
  }

  @override
  $RawSmsEntriesTable createAlias(String alias) {
    return $RawSmsEntriesTable(attachedDatabase, alias);
  }
}

class RawSmsEntry extends DataClass implements Insertable<RawSmsEntry> {
  final String id;
  final String sender;
  final String snippet;
  final String body;
  final String status;
  final String timeLabel;
  final DateTime receivedAt;
  final String templateId;
  final String stage;
  final String linkedTransactionId;
  const RawSmsEntry({
    required this.id,
    required this.sender,
    required this.snippet,
    required this.body,
    required this.status,
    required this.timeLabel,
    required this.receivedAt,
    required this.templateId,
    required this.stage,
    required this.linkedTransactionId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sender'] = Variable<String>(sender);
    map['snippet'] = Variable<String>(snippet);
    map['body'] = Variable<String>(body);
    map['status'] = Variable<String>(status);
    map['time_label'] = Variable<String>(timeLabel);
    map['received_at'] = Variable<DateTime>(receivedAt);
    map['template_id'] = Variable<String>(templateId);
    map['stage'] = Variable<String>(stage);
    map['linked_transaction_id'] = Variable<String>(linkedTransactionId);
    return map;
  }

  RawSmsEntriesCompanion toCompanion(bool nullToAbsent) {
    return RawSmsEntriesCompanion(
      id: Value(id),
      sender: Value(sender),
      snippet: Value(snippet),
      body: Value(body),
      status: Value(status),
      timeLabel: Value(timeLabel),
      receivedAt: Value(receivedAt),
      templateId: Value(templateId),
      stage: Value(stage),
      linkedTransactionId: Value(linkedTransactionId),
    );
  }

  factory RawSmsEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RawSmsEntry(
      id: serializer.fromJson<String>(json['id']),
      sender: serializer.fromJson<String>(json['sender']),
      snippet: serializer.fromJson<String>(json['snippet']),
      body: serializer.fromJson<String>(json['body']),
      status: serializer.fromJson<String>(json['status']),
      timeLabel: serializer.fromJson<String>(json['timeLabel']),
      receivedAt: serializer.fromJson<DateTime>(json['receivedAt']),
      templateId: serializer.fromJson<String>(json['templateId']),
      stage: serializer.fromJson<String>(json['stage']),
      linkedTransactionId: serializer.fromJson<String>(
        json['linkedTransactionId'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sender': serializer.toJson<String>(sender),
      'snippet': serializer.toJson<String>(snippet),
      'body': serializer.toJson<String>(body),
      'status': serializer.toJson<String>(status),
      'timeLabel': serializer.toJson<String>(timeLabel),
      'receivedAt': serializer.toJson<DateTime>(receivedAt),
      'templateId': serializer.toJson<String>(templateId),
      'stage': serializer.toJson<String>(stage),
      'linkedTransactionId': serializer.toJson<String>(linkedTransactionId),
    };
  }

  RawSmsEntry copyWith({
    String? id,
    String? sender,
    String? snippet,
    String? body,
    String? status,
    String? timeLabel,
    DateTime? receivedAt,
    String? templateId,
    String? stage,
    String? linkedTransactionId,
  }) => RawSmsEntry(
    id: id ?? this.id,
    sender: sender ?? this.sender,
    snippet: snippet ?? this.snippet,
    body: body ?? this.body,
    status: status ?? this.status,
    timeLabel: timeLabel ?? this.timeLabel,
    receivedAt: receivedAt ?? this.receivedAt,
    templateId: templateId ?? this.templateId,
    stage: stage ?? this.stage,
    linkedTransactionId: linkedTransactionId ?? this.linkedTransactionId,
  );
  RawSmsEntry copyWithCompanion(RawSmsEntriesCompanion data) {
    return RawSmsEntry(
      id: data.id.present ? data.id.value : this.id,
      sender: data.sender.present ? data.sender.value : this.sender,
      snippet: data.snippet.present ? data.snippet.value : this.snippet,
      body: data.body.present ? data.body.value : this.body,
      status: data.status.present ? data.status.value : this.status,
      timeLabel: data.timeLabel.present ? data.timeLabel.value : this.timeLabel,
      receivedAt: data.receivedAt.present
          ? data.receivedAt.value
          : this.receivedAt,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      stage: data.stage.present ? data.stage.value : this.stage,
      linkedTransactionId: data.linkedTransactionId.present
          ? data.linkedTransactionId.value
          : this.linkedTransactionId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RawSmsEntry(')
          ..write('id: $id, ')
          ..write('sender: $sender, ')
          ..write('snippet: $snippet, ')
          ..write('body: $body, ')
          ..write('status: $status, ')
          ..write('timeLabel: $timeLabel, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('templateId: $templateId, ')
          ..write('stage: $stage, ')
          ..write('linkedTransactionId: $linkedTransactionId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sender,
    snippet,
    body,
    status,
    timeLabel,
    receivedAt,
    templateId,
    stage,
    linkedTransactionId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RawSmsEntry &&
          other.id == this.id &&
          other.sender == this.sender &&
          other.snippet == this.snippet &&
          other.body == this.body &&
          other.status == this.status &&
          other.timeLabel == this.timeLabel &&
          other.receivedAt == this.receivedAt &&
          other.templateId == this.templateId &&
          other.stage == this.stage &&
          other.linkedTransactionId == this.linkedTransactionId);
}

class RawSmsEntriesCompanion extends UpdateCompanion<RawSmsEntry> {
  final Value<String> id;
  final Value<String> sender;
  final Value<String> snippet;
  final Value<String> body;
  final Value<String> status;
  final Value<String> timeLabel;
  final Value<DateTime> receivedAt;
  final Value<String> templateId;
  final Value<String> stage;
  final Value<String> linkedTransactionId;
  final Value<int> rowid;
  const RawSmsEntriesCompanion({
    this.id = const Value.absent(),
    this.sender = const Value.absent(),
    this.snippet = const Value.absent(),
    this.body = const Value.absent(),
    this.status = const Value.absent(),
    this.timeLabel = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.templateId = const Value.absent(),
    this.stage = const Value.absent(),
    this.linkedTransactionId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RawSmsEntriesCompanion.insert({
    required String id,
    required String sender,
    required String snippet,
    required String body,
    required String status,
    required String timeLabel,
    required DateTime receivedAt,
    required String templateId,
    required String stage,
    required String linkedTransactionId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sender = Value(sender),
       snippet = Value(snippet),
       body = Value(body),
       status = Value(status),
       timeLabel = Value(timeLabel),
       receivedAt = Value(receivedAt),
       templateId = Value(templateId),
       stage = Value(stage),
       linkedTransactionId = Value(linkedTransactionId);
  static Insertable<RawSmsEntry> custom({
    Expression<String>? id,
    Expression<String>? sender,
    Expression<String>? snippet,
    Expression<String>? body,
    Expression<String>? status,
    Expression<String>? timeLabel,
    Expression<DateTime>? receivedAt,
    Expression<String>? templateId,
    Expression<String>? stage,
    Expression<String>? linkedTransactionId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sender != null) 'sender': sender,
      if (snippet != null) 'snippet': snippet,
      if (body != null) 'body': body,
      if (status != null) 'status': status,
      if (timeLabel != null) 'time_label': timeLabel,
      if (receivedAt != null) 'received_at': receivedAt,
      if (templateId != null) 'template_id': templateId,
      if (stage != null) 'stage': stage,
      if (linkedTransactionId != null)
        'linked_transaction_id': linkedTransactionId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RawSmsEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? sender,
    Value<String>? snippet,
    Value<String>? body,
    Value<String>? status,
    Value<String>? timeLabel,
    Value<DateTime>? receivedAt,
    Value<String>? templateId,
    Value<String>? stage,
    Value<String>? linkedTransactionId,
    Value<int>? rowid,
  }) {
    return RawSmsEntriesCompanion(
      id: id ?? this.id,
      sender: sender ?? this.sender,
      snippet: snippet ?? this.snippet,
      body: body ?? this.body,
      status: status ?? this.status,
      timeLabel: timeLabel ?? this.timeLabel,
      receivedAt: receivedAt ?? this.receivedAt,
      templateId: templateId ?? this.templateId,
      stage: stage ?? this.stage,
      linkedTransactionId: linkedTransactionId ?? this.linkedTransactionId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sender.present) {
      map['sender'] = Variable<String>(sender.value);
    }
    if (snippet.present) {
      map['snippet'] = Variable<String>(snippet.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (timeLabel.present) {
      map['time_label'] = Variable<String>(timeLabel.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<DateTime>(receivedAt.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<String>(templateId.value);
    }
    if (stage.present) {
      map['stage'] = Variable<String>(stage.value);
    }
    if (linkedTransactionId.present) {
      map['linked_transaction_id'] = Variable<String>(
        linkedTransactionId.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RawSmsEntriesCompanion(')
          ..write('id: $id, ')
          ..write('sender: $sender, ')
          ..write('snippet: $snippet, ')
          ..write('body: $body, ')
          ..write('status: $status, ')
          ..write('timeLabel: $timeLabel, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('templateId: $templateId, ')
          ..write('stage: $stage, ')
          ..write('linkedTransactionId: $linkedTransactionId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoryEntriesTable extends CategoryEntries
    with TableInfo<$CategoryEntriesTable, CategoryEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoryEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'category_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  CategoryEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryEntry(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $CategoryEntriesTable createAlias(String alias) {
    return $CategoryEntriesTable(attachedDatabase, alias);
  }
}

class CategoryEntry extends DataClass implements Insertable<CategoryEntry> {
  final String name;
  const CategoryEntry({required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    return map;
  }

  CategoryEntriesCompanion toCompanion(bool nullToAbsent) {
    return CategoryEntriesCompanion(name: Value(name));
  }

  factory CategoryEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryEntry(name: serializer.fromJson<String>(json['name']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'name': serializer.toJson<String>(name)};
  }

  CategoryEntry copyWith({String? name}) =>
      CategoryEntry(name: name ?? this.name);
  CategoryEntry copyWithCompanion(CategoryEntriesCompanion data) {
    return CategoryEntry(name: data.name.present ? data.name.value : this.name);
  }

  @override
  String toString() {
    return (StringBuffer('CategoryEntry(')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => name.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryEntry && other.name == this.name);
}

class CategoryEntriesCompanion extends UpdateCompanion<CategoryEntry> {
  final Value<String> name;
  final Value<int> rowid;
  const CategoryEntriesCompanion({
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoryEntriesCompanion.insert({
    required String name,
    this.rowid = const Value.absent(),
  }) : name = Value(name);
  static Insertable<CategoryEntry> custom({
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoryEntriesCompanion copyWith({Value<String>? name, Value<int>? rowid}) {
    return CategoryEntriesCompanion(
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoryEntriesCompanion(')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$TraceDatabase extends GeneratedDatabase {
  _$TraceDatabase(QueryExecutor e) : super(e);
  $TraceDatabaseManager get managers => $TraceDatabaseManager(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $CorrectionsTable corrections = $CorrectionsTable(this);
  late final $TemplatesTable templates = $TemplatesTable(this);
  late final $RawSmsEntriesTable rawSmsEntries = $RawSmsEntriesTable(this);
  late final $CategoryEntriesTable categoryEntries = $CategoryEntriesTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    transactions,
    corrections,
    templates,
    rawSmsEntries,
    categoryEntries,
  ];
}

typedef $$TransactionsTableCreateCompanionBuilder =
    TransactionsCompanion Function({
      required String id,
      required String merchant,
      required String category,
      required int amount,
      required String direction,
      required String dateLabel,
      required DateTime occurredAt,
      required String accountTag,
      required String templateId,
      required String smsId,
      required String rawSmsBody,
      required String sender,
      Value<bool> isFlagged,
      Value<bool> isSelfTransfer,
      Value<int?> personalShareAmount,
      Value<String> parsedBy,
      Value<int> rowid,
    });
typedef $$TransactionsTableUpdateCompanionBuilder =
    TransactionsCompanion Function({
      Value<String> id,
      Value<String> merchant,
      Value<String> category,
      Value<int> amount,
      Value<String> direction,
      Value<String> dateLabel,
      Value<DateTime> occurredAt,
      Value<String> accountTag,
      Value<String> templateId,
      Value<String> smsId,
      Value<String> rawSmsBody,
      Value<String> sender,
      Value<bool> isFlagged,
      Value<bool> isSelfTransfer,
      Value<int?> personalShareAmount,
      Value<String> parsedBy,
      Value<int> rowid,
    });

class $$TransactionsTableFilterComposer
    extends Composer<_$TraceDatabase, $TransactionsTable> {
  $$TransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get merchant => $composableBuilder(
    column: $table.merchant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateLabel => $composableBuilder(
    column: $table.dateLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountTag => $composableBuilder(
    column: $table.accountTag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get smsId => $composableBuilder(
    column: $table.smsId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawSmsBody => $composableBuilder(
    column: $table.rawSmsBody,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFlagged => $composableBuilder(
    column: $table.isFlagged,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSelfTransfer => $composableBuilder(
    column: $table.isSelfTransfer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get personalShareAmount => $composableBuilder(
    column: $table.personalShareAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parsedBy => $composableBuilder(
    column: $table.parsedBy,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TransactionsTableOrderingComposer
    extends Composer<_$TraceDatabase, $TransactionsTable> {
  $$TransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get merchant => $composableBuilder(
    column: $table.merchant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateLabel => $composableBuilder(
    column: $table.dateLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountTag => $composableBuilder(
    column: $table.accountTag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get smsId => $composableBuilder(
    column: $table.smsId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawSmsBody => $composableBuilder(
    column: $table.rawSmsBody,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFlagged => $composableBuilder(
    column: $table.isFlagged,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSelfTransfer => $composableBuilder(
    column: $table.isSelfTransfer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get personalShareAmount => $composableBuilder(
    column: $table.personalShareAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parsedBy => $composableBuilder(
    column: $table.parsedBy,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TransactionsTableAnnotationComposer
    extends Composer<_$TraceDatabase, $TransactionsTable> {
  $$TransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get merchant =>
      $composableBuilder(column: $table.merchant, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumn<String> get dateLabel =>
      $composableBuilder(column: $table.dateLabel, builder: (column) => column);

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accountTag => $composableBuilder(
    column: $table.accountTag,
    builder: (column) => column,
  );

  GeneratedColumn<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get smsId =>
      $composableBuilder(column: $table.smsId, builder: (column) => column);

  GeneratedColumn<String> get rawSmsBody => $composableBuilder(
    column: $table.rawSmsBody,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sender =>
      $composableBuilder(column: $table.sender, builder: (column) => column);

  GeneratedColumn<bool> get isFlagged =>
      $composableBuilder(column: $table.isFlagged, builder: (column) => column);

  GeneratedColumn<bool> get isSelfTransfer => $composableBuilder(
    column: $table.isSelfTransfer,
    builder: (column) => column,
  );

  GeneratedColumn<int> get personalShareAmount => $composableBuilder(
    column: $table.personalShareAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get parsedBy =>
      $composableBuilder(column: $table.parsedBy, builder: (column) => column);
}

class $$TransactionsTableTableManager
    extends
        RootTableManager<
          _$TraceDatabase,
          $TransactionsTable,
          Transaction,
          $$TransactionsTableFilterComposer,
          $$TransactionsTableOrderingComposer,
          $$TransactionsTableAnnotationComposer,
          $$TransactionsTableCreateCompanionBuilder,
          $$TransactionsTableUpdateCompanionBuilder,
          (
            Transaction,
            BaseReferences<_$TraceDatabase, $TransactionsTable, Transaction>,
          ),
          Transaction,
          PrefetchHooks Function()
        > {
  $$TransactionsTableTableManager(_$TraceDatabase db, $TransactionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> merchant = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> direction = const Value.absent(),
                Value<String> dateLabel = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<String> accountTag = const Value.absent(),
                Value<String> templateId = const Value.absent(),
                Value<String> smsId = const Value.absent(),
                Value<String> rawSmsBody = const Value.absent(),
                Value<String> sender = const Value.absent(),
                Value<bool> isFlagged = const Value.absent(),
                Value<bool> isSelfTransfer = const Value.absent(),
                Value<int?> personalShareAmount = const Value.absent(),
                Value<String> parsedBy = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion(
                id: id,
                merchant: merchant,
                category: category,
                amount: amount,
                direction: direction,
                dateLabel: dateLabel,
                occurredAt: occurredAt,
                accountTag: accountTag,
                templateId: templateId,
                smsId: smsId,
                rawSmsBody: rawSmsBody,
                sender: sender,
                isFlagged: isFlagged,
                isSelfTransfer: isSelfTransfer,
                personalShareAmount: personalShareAmount,
                parsedBy: parsedBy,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String merchant,
                required String category,
                required int amount,
                required String direction,
                required String dateLabel,
                required DateTime occurredAt,
                required String accountTag,
                required String templateId,
                required String smsId,
                required String rawSmsBody,
                required String sender,
                Value<bool> isFlagged = const Value.absent(),
                Value<bool> isSelfTransfer = const Value.absent(),
                Value<int?> personalShareAmount = const Value.absent(),
                Value<String> parsedBy = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion.insert(
                id: id,
                merchant: merchant,
                category: category,
                amount: amount,
                direction: direction,
                dateLabel: dateLabel,
                occurredAt: occurredAt,
                accountTag: accountTag,
                templateId: templateId,
                smsId: smsId,
                rawSmsBody: rawSmsBody,
                sender: sender,
                isFlagged: isFlagged,
                isSelfTransfer: isSelfTransfer,
                personalShareAmount: personalShareAmount,
                parsedBy: parsedBy,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$TraceDatabase,
      $TransactionsTable,
      Transaction,
      $$TransactionsTableFilterComposer,
      $$TransactionsTableOrderingComposer,
      $$TransactionsTableAnnotationComposer,
      $$TransactionsTableCreateCompanionBuilder,
      $$TransactionsTableUpdateCompanionBuilder,
      (
        Transaction,
        BaseReferences<_$TraceDatabase, $TransactionsTable, Transaction>,
      ),
      Transaction,
      PrefetchHooks Function()
    >;
typedef $$CorrectionsTableCreateCompanionBuilder =
    CorrectionsCompanion Function({
      required String id,
      required String type,
      required String transactionId,
      required String label,
      required String detail,
      required String dateLabel,
      required double opacity,
      Value<int> rowid,
    });
typedef $$CorrectionsTableUpdateCompanionBuilder =
    CorrectionsCompanion Function({
      Value<String> id,
      Value<String> type,
      Value<String> transactionId,
      Value<String> label,
      Value<String> detail,
      Value<String> dateLabel,
      Value<double> opacity,
      Value<int> rowid,
    });

class $$CorrectionsTableFilterComposer
    extends Composer<_$TraceDatabase, $CorrectionsTable> {
  $$CorrectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateLabel => $composableBuilder(
    column: $table.dateLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get opacity => $composableBuilder(
    column: $table.opacity,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CorrectionsTableOrderingComposer
    extends Composer<_$TraceDatabase, $CorrectionsTable> {
  $$CorrectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateLabel => $composableBuilder(
    column: $table.dateLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get opacity => $composableBuilder(
    column: $table.opacity,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CorrectionsTableAnnotationComposer
    extends Composer<_$TraceDatabase, $CorrectionsTable> {
  $$CorrectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  GeneratedColumn<String> get dateLabel =>
      $composableBuilder(column: $table.dateLabel, builder: (column) => column);

  GeneratedColumn<double> get opacity =>
      $composableBuilder(column: $table.opacity, builder: (column) => column);
}

class $$CorrectionsTableTableManager
    extends
        RootTableManager<
          _$TraceDatabase,
          $CorrectionsTable,
          Correction,
          $$CorrectionsTableFilterComposer,
          $$CorrectionsTableOrderingComposer,
          $$CorrectionsTableAnnotationComposer,
          $$CorrectionsTableCreateCompanionBuilder,
          $$CorrectionsTableUpdateCompanionBuilder,
          (
            Correction,
            BaseReferences<_$TraceDatabase, $CorrectionsTable, Correction>,
          ),
          Correction,
          PrefetchHooks Function()
        > {
  $$CorrectionsTableTableManager(_$TraceDatabase db, $CorrectionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CorrectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CorrectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CorrectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> transactionId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> detail = const Value.absent(),
                Value<String> dateLabel = const Value.absent(),
                Value<double> opacity = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CorrectionsCompanion(
                id: id,
                type: type,
                transactionId: transactionId,
                label: label,
                detail: detail,
                dateLabel: dateLabel,
                opacity: opacity,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String type,
                required String transactionId,
                required String label,
                required String detail,
                required String dateLabel,
                required double opacity,
                Value<int> rowid = const Value.absent(),
              }) => CorrectionsCompanion.insert(
                id: id,
                type: type,
                transactionId: transactionId,
                label: label,
                detail: detail,
                dateLabel: dateLabel,
                opacity: opacity,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CorrectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$TraceDatabase,
      $CorrectionsTable,
      Correction,
      $$CorrectionsTableFilterComposer,
      $$CorrectionsTableOrderingComposer,
      $$CorrectionsTableAnnotationComposer,
      $$CorrectionsTableCreateCompanionBuilder,
      $$CorrectionsTableUpdateCompanionBuilder,
      (
        Correction,
        BaseReferences<_$TraceDatabase, $CorrectionsTable, Correction>,
      ),
      Correction,
      PrefetchHooks Function()
    >;
typedef $$TemplatesTableCreateCompanionBuilder =
    TemplatesCompanion Function({
      required String id,
      required String institution,
      required String senderPattern,
      required String intent,
      required String accountTag,
      required String placeholderPattern,
      Value<String?> regexPattern,
      Value<String?> forcedCategory,
      Value<String?> example,
      Value<String?> confidence,
      Value<bool> isPreloaded,
      Value<bool> isModified,
      Value<int> version,
      Value<int> rowid,
    });
typedef $$TemplatesTableUpdateCompanionBuilder =
    TemplatesCompanion Function({
      Value<String> id,
      Value<String> institution,
      Value<String> senderPattern,
      Value<String> intent,
      Value<String> accountTag,
      Value<String> placeholderPattern,
      Value<String?> regexPattern,
      Value<String?> forcedCategory,
      Value<String?> example,
      Value<String?> confidence,
      Value<bool> isPreloaded,
      Value<bool> isModified,
      Value<int> version,
      Value<int> rowid,
    });

class $$TemplatesTableFilterComposer
    extends Composer<_$TraceDatabase, $TemplatesTable> {
  $$TemplatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senderPattern => $composableBuilder(
    column: $table.senderPattern,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get intent => $composableBuilder(
    column: $table.intent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountTag => $composableBuilder(
    column: $table.accountTag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get placeholderPattern => $composableBuilder(
    column: $table.placeholderPattern,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get regexPattern => $composableBuilder(
    column: $table.regexPattern,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get forcedCategory => $composableBuilder(
    column: $table.forcedCategory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get example => $composableBuilder(
    column: $table.example,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPreloaded => $composableBuilder(
    column: $table.isPreloaded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isModified => $composableBuilder(
    column: $table.isModified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TemplatesTableOrderingComposer
    extends Composer<_$TraceDatabase, $TemplatesTable> {
  $$TemplatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senderPattern => $composableBuilder(
    column: $table.senderPattern,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get intent => $composableBuilder(
    column: $table.intent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountTag => $composableBuilder(
    column: $table.accountTag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get placeholderPattern => $composableBuilder(
    column: $table.placeholderPattern,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get regexPattern => $composableBuilder(
    column: $table.regexPattern,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get forcedCategory => $composableBuilder(
    column: $table.forcedCategory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get example => $composableBuilder(
    column: $table.example,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPreloaded => $composableBuilder(
    column: $table.isPreloaded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isModified => $composableBuilder(
    column: $table.isModified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TemplatesTableAnnotationComposer
    extends Composer<_$TraceDatabase, $TemplatesTable> {
  $$TemplatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => column,
  );

  GeneratedColumn<String> get senderPattern => $composableBuilder(
    column: $table.senderPattern,
    builder: (column) => column,
  );

  GeneratedColumn<String> get intent =>
      $composableBuilder(column: $table.intent, builder: (column) => column);

  GeneratedColumn<String> get accountTag => $composableBuilder(
    column: $table.accountTag,
    builder: (column) => column,
  );

  GeneratedColumn<String> get placeholderPattern => $composableBuilder(
    column: $table.placeholderPattern,
    builder: (column) => column,
  );

  GeneratedColumn<String> get regexPattern => $composableBuilder(
    column: $table.regexPattern,
    builder: (column) => column,
  );

  GeneratedColumn<String> get forcedCategory => $composableBuilder(
    column: $table.forcedCategory,
    builder: (column) => column,
  );

  GeneratedColumn<String> get example =>
      $composableBuilder(column: $table.example, builder: (column) => column);

  GeneratedColumn<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPreloaded => $composableBuilder(
    column: $table.isPreloaded,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isModified => $composableBuilder(
    column: $table.isModified,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);
}

class $$TemplatesTableTableManager
    extends
        RootTableManager<
          _$TraceDatabase,
          $TemplatesTable,
          Template,
          $$TemplatesTableFilterComposer,
          $$TemplatesTableOrderingComposer,
          $$TemplatesTableAnnotationComposer,
          $$TemplatesTableCreateCompanionBuilder,
          $$TemplatesTableUpdateCompanionBuilder,
          (
            Template,
            BaseReferences<_$TraceDatabase, $TemplatesTable, Template>,
          ),
          Template,
          PrefetchHooks Function()
        > {
  $$TemplatesTableTableManager(_$TraceDatabase db, $TemplatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TemplatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TemplatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TemplatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> institution = const Value.absent(),
                Value<String> senderPattern = const Value.absent(),
                Value<String> intent = const Value.absent(),
                Value<String> accountTag = const Value.absent(),
                Value<String> placeholderPattern = const Value.absent(),
                Value<String?> regexPattern = const Value.absent(),
                Value<String?> forcedCategory = const Value.absent(),
                Value<String?> example = const Value.absent(),
                Value<String?> confidence = const Value.absent(),
                Value<bool> isPreloaded = const Value.absent(),
                Value<bool> isModified = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TemplatesCompanion(
                id: id,
                institution: institution,
                senderPattern: senderPattern,
                intent: intent,
                accountTag: accountTag,
                placeholderPattern: placeholderPattern,
                regexPattern: regexPattern,
                forcedCategory: forcedCategory,
                example: example,
                confidence: confidence,
                isPreloaded: isPreloaded,
                isModified: isModified,
                version: version,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String institution,
                required String senderPattern,
                required String intent,
                required String accountTag,
                required String placeholderPattern,
                Value<String?> regexPattern = const Value.absent(),
                Value<String?> forcedCategory = const Value.absent(),
                Value<String?> example = const Value.absent(),
                Value<String?> confidence = const Value.absent(),
                Value<bool> isPreloaded = const Value.absent(),
                Value<bool> isModified = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TemplatesCompanion.insert(
                id: id,
                institution: institution,
                senderPattern: senderPattern,
                intent: intent,
                accountTag: accountTag,
                placeholderPattern: placeholderPattern,
                regexPattern: regexPattern,
                forcedCategory: forcedCategory,
                example: example,
                confidence: confidence,
                isPreloaded: isPreloaded,
                isModified: isModified,
                version: version,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TemplatesTableProcessedTableManager =
    ProcessedTableManager<
      _$TraceDatabase,
      $TemplatesTable,
      Template,
      $$TemplatesTableFilterComposer,
      $$TemplatesTableOrderingComposer,
      $$TemplatesTableAnnotationComposer,
      $$TemplatesTableCreateCompanionBuilder,
      $$TemplatesTableUpdateCompanionBuilder,
      (Template, BaseReferences<_$TraceDatabase, $TemplatesTable, Template>),
      Template,
      PrefetchHooks Function()
    >;
typedef $$RawSmsEntriesTableCreateCompanionBuilder =
    RawSmsEntriesCompanion Function({
      required String id,
      required String sender,
      required String snippet,
      required String body,
      required String status,
      required String timeLabel,
      required DateTime receivedAt,
      required String templateId,
      required String stage,
      required String linkedTransactionId,
      Value<int> rowid,
    });
typedef $$RawSmsEntriesTableUpdateCompanionBuilder =
    RawSmsEntriesCompanion Function({
      Value<String> id,
      Value<String> sender,
      Value<String> snippet,
      Value<String> body,
      Value<String> status,
      Value<String> timeLabel,
      Value<DateTime> receivedAt,
      Value<String> templateId,
      Value<String> stage,
      Value<String> linkedTransactionId,
      Value<int> rowid,
    });

class $$RawSmsEntriesTableFilterComposer
    extends Composer<_$TraceDatabase, $RawSmsEntriesTable> {
  $$RawSmsEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get snippet => $composableBuilder(
    column: $table.snippet,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeLabel => $composableBuilder(
    column: $table.timeLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkedTransactionId => $composableBuilder(
    column: $table.linkedTransactionId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RawSmsEntriesTableOrderingComposer
    extends Composer<_$TraceDatabase, $RawSmsEntriesTable> {
  $$RawSmsEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get snippet => $composableBuilder(
    column: $table.snippet,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeLabel => $composableBuilder(
    column: $table.timeLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkedTransactionId => $composableBuilder(
    column: $table.linkedTransactionId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RawSmsEntriesTableAnnotationComposer
    extends Composer<_$TraceDatabase, $RawSmsEntriesTable> {
  $$RawSmsEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sender =>
      $composableBuilder(column: $table.sender, builder: (column) => column);

  GeneratedColumn<String> get snippet =>
      $composableBuilder(column: $table.snippet, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get timeLabel =>
      $composableBuilder(column: $table.timeLabel, builder: (column) => column);

  GeneratedColumn<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stage =>
      $composableBuilder(column: $table.stage, builder: (column) => column);

  GeneratedColumn<String> get linkedTransactionId => $composableBuilder(
    column: $table.linkedTransactionId,
    builder: (column) => column,
  );
}

class $$RawSmsEntriesTableTableManager
    extends
        RootTableManager<
          _$TraceDatabase,
          $RawSmsEntriesTable,
          RawSmsEntry,
          $$RawSmsEntriesTableFilterComposer,
          $$RawSmsEntriesTableOrderingComposer,
          $$RawSmsEntriesTableAnnotationComposer,
          $$RawSmsEntriesTableCreateCompanionBuilder,
          $$RawSmsEntriesTableUpdateCompanionBuilder,
          (
            RawSmsEntry,
            BaseReferences<_$TraceDatabase, $RawSmsEntriesTable, RawSmsEntry>,
          ),
          RawSmsEntry,
          PrefetchHooks Function()
        > {
  $$RawSmsEntriesTableTableManager(
    _$TraceDatabase db,
    $RawSmsEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RawSmsEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RawSmsEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RawSmsEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sender = const Value.absent(),
                Value<String> snippet = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> timeLabel = const Value.absent(),
                Value<DateTime> receivedAt = const Value.absent(),
                Value<String> templateId = const Value.absent(),
                Value<String> stage = const Value.absent(),
                Value<String> linkedTransactionId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RawSmsEntriesCompanion(
                id: id,
                sender: sender,
                snippet: snippet,
                body: body,
                status: status,
                timeLabel: timeLabel,
                receivedAt: receivedAt,
                templateId: templateId,
                stage: stage,
                linkedTransactionId: linkedTransactionId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sender,
                required String snippet,
                required String body,
                required String status,
                required String timeLabel,
                required DateTime receivedAt,
                required String templateId,
                required String stage,
                required String linkedTransactionId,
                Value<int> rowid = const Value.absent(),
              }) => RawSmsEntriesCompanion.insert(
                id: id,
                sender: sender,
                snippet: snippet,
                body: body,
                status: status,
                timeLabel: timeLabel,
                receivedAt: receivedAt,
                templateId: templateId,
                stage: stage,
                linkedTransactionId: linkedTransactionId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RawSmsEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$TraceDatabase,
      $RawSmsEntriesTable,
      RawSmsEntry,
      $$RawSmsEntriesTableFilterComposer,
      $$RawSmsEntriesTableOrderingComposer,
      $$RawSmsEntriesTableAnnotationComposer,
      $$RawSmsEntriesTableCreateCompanionBuilder,
      $$RawSmsEntriesTableUpdateCompanionBuilder,
      (
        RawSmsEntry,
        BaseReferences<_$TraceDatabase, $RawSmsEntriesTable, RawSmsEntry>,
      ),
      RawSmsEntry,
      PrefetchHooks Function()
    >;
typedef $$CategoryEntriesTableCreateCompanionBuilder =
    CategoryEntriesCompanion Function({required String name, Value<int> rowid});
typedef $$CategoryEntriesTableUpdateCompanionBuilder =
    CategoryEntriesCompanion Function({Value<String> name, Value<int> rowid});

class $$CategoryEntriesTableFilterComposer
    extends Composer<_$TraceDatabase, $CategoryEntriesTable> {
  $$CategoryEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoryEntriesTableOrderingComposer
    extends Composer<_$TraceDatabase, $CategoryEntriesTable> {
  $$CategoryEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoryEntriesTableAnnotationComposer
    extends Composer<_$TraceDatabase, $CategoryEntriesTable> {
  $$CategoryEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);
}

class $$CategoryEntriesTableTableManager
    extends
        RootTableManager<
          _$TraceDatabase,
          $CategoryEntriesTable,
          CategoryEntry,
          $$CategoryEntriesTableFilterComposer,
          $$CategoryEntriesTableOrderingComposer,
          $$CategoryEntriesTableAnnotationComposer,
          $$CategoryEntriesTableCreateCompanionBuilder,
          $$CategoryEntriesTableUpdateCompanionBuilder,
          (
            CategoryEntry,
            BaseReferences<
              _$TraceDatabase,
              $CategoryEntriesTable,
              CategoryEntry
            >,
          ),
          CategoryEntry,
          PrefetchHooks Function()
        > {
  $$CategoryEntriesTableTableManager(
    _$TraceDatabase db,
    $CategoryEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoryEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoryEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoryEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> name = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoryEntriesCompanion(name: name, rowid: rowid),
          createCompanionCallback:
              ({
                required String name,
                Value<int> rowid = const Value.absent(),
              }) => CategoryEntriesCompanion.insert(name: name, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CategoryEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$TraceDatabase,
      $CategoryEntriesTable,
      CategoryEntry,
      $$CategoryEntriesTableFilterComposer,
      $$CategoryEntriesTableOrderingComposer,
      $$CategoryEntriesTableAnnotationComposer,
      $$CategoryEntriesTableCreateCompanionBuilder,
      $$CategoryEntriesTableUpdateCompanionBuilder,
      (
        CategoryEntry,
        BaseReferences<_$TraceDatabase, $CategoryEntriesTable, CategoryEntry>,
      ),
      CategoryEntry,
      PrefetchHooks Function()
    >;

class $TraceDatabaseManager {
  final _$TraceDatabase _db;
  $TraceDatabaseManager(this._db);
  $$TransactionsTableTableManager get transactions =>
      $$TransactionsTableTableManager(_db, _db.transactions);
  $$CorrectionsTableTableManager get corrections =>
      $$CorrectionsTableTableManager(_db, _db.corrections);
  $$TemplatesTableTableManager get templates =>
      $$TemplatesTableTableManager(_db, _db.templates);
  $$RawSmsEntriesTableTableManager get rawSmsEntries =>
      $$RawSmsEntriesTableTableManager(_db, _db.rawSmsEntries);
  $$CategoryEntriesTableTableManager get categoryEntries =>
      $$CategoryEntriesTableTableManager(_db, _db.categoryEntries);
}
