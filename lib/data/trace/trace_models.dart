enum TraceDirection { debit, credit }

enum CorrectionType { anomaly, uncategorized, duplicate, selfTransfer }

enum SmsStatus { parsed, ignored, unrecognized, failed }

enum TemplateIntent { debit, credit, ignore }

class TraceTransaction {
  const TraceTransaction({
    required this.id,
    required this.merchant,
    required this.category,
    required this.amount,
    required this.direction,
    required this.dateLabel,
    required this.dateTime,
    required this.accountTag,
    required this.templateId,
    required this.smsId,
    required this.rawSmsBody,
    required this.sender,
    this.isFlagged = false,
    this.isSelfTransfer = false,
    this.personalShareAmount,
    this.parsedBy = 'manual',
  });

  final String id;
  final String merchant;
  final String category;
  final int amount;
  final TraceDirection direction;
  final String dateLabel;
  final DateTime dateTime;
  final String accountTag;
  final String templateId;
  final String smsId;
  final String rawSmsBody;
  final String sender;
  final bool isFlagged;
  final bool isSelfTransfer;
  final int? personalShareAmount;
  final String parsedBy;

  TraceTransaction copyWith({
    String? merchant,
    String? category,
    int? amount,
    TraceDirection? direction,
    String? dateLabel,
    DateTime? dateTime,
    String? accountTag,
    String? templateId,
    String? smsId,
    String? rawSmsBody,
    String? sender,
    bool? isFlagged,
    bool? isSelfTransfer,
    int? personalShareAmount,
    bool clearPersonalShareAmount = false,
    String? parsedBy,
  }) {
    return TraceTransaction(
      id: id,
      merchant: merchant ?? this.merchant,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      direction: direction ?? this.direction,
      dateLabel: dateLabel ?? this.dateLabel,
      dateTime: dateTime ?? this.dateTime,
      accountTag: accountTag ?? this.accountTag,
      templateId: templateId ?? this.templateId,
      smsId: smsId ?? this.smsId,
      rawSmsBody: rawSmsBody ?? this.rawSmsBody,
      sender: sender ?? this.sender,
      isFlagged: isFlagged ?? this.isFlagged,
      isSelfTransfer: isSelfTransfer ?? this.isSelfTransfer,
      personalShareAmount: clearPersonalShareAmount
          ? null
          : personalShareAmount ?? this.personalShareAmount,
      parsedBy: parsedBy ?? this.parsedBy,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'merchant': merchant,
      'category': category,
      'amount': amount,
      'direction': direction.name,
      'dateLabel': dateLabel,
      'dateTime': dateTime.toIso8601String(),
      'accountTag': accountTag,
      'templateId': templateId,
      'smsId': smsId,
      'rawSmsBody': rawSmsBody,
      'sender': sender,
      'isFlagged': isFlagged,
      'isSelfTransfer': isSelfTransfer,
      'personalShareAmount': personalShareAmount,
      'parsedBy': parsedBy,
    };
  }

  factory TraceTransaction.fromMap(Map<String, dynamic> map) {
    return TraceTransaction(
      id: map['id'] as String,
      merchant: map['merchant'] as String,
      category: map['category'] as String,
      amount: map['amount'] as int,
      direction: TraceDirection.values.byName(map['direction'] as String),
      dateLabel: map['dateLabel'] as String,
      dateTime: DateTime.parse(map['dateTime'] as String),
      accountTag: map['accountTag'] as String,
      templateId: map['templateId'] as String,
      smsId: map['smsId'] as String,
      rawSmsBody: map['rawSmsBody'] as String,
      sender: map['sender'] as String,
      isFlagged: map['isFlagged'] as bool? ?? false,
      isSelfTransfer: map['isSelfTransfer'] as bool? ?? false,
      personalShareAmount: map['personalShareAmount'] as int?,
      parsedBy: map['parsedBy'] as String? ?? 'manual',
    );
  }
}

class TraceCorrection {
  const TraceCorrection({
    required this.id,
    required this.type,
    required this.transactionId,
    required this.label,
    required this.detail,
    required this.dateLabel,
    required this.opacity,
  });

  final String id;
  final CorrectionType type;
  final String transactionId;
  final String label;
  final String detail;
  final String dateLabel;
  final double opacity;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.name,
      'transactionId': transactionId,
      'label': label,
      'detail': detail,
      'dateLabel': dateLabel,
      'opacity': opacity,
    };
  }

  factory TraceCorrection.fromMap(Map<String, dynamic> map) {
    return TraceCorrection(
      id: map['id'] as String,
      type: CorrectionType.values.byName(map['type'] as String),
      transactionId: map['transactionId'] as String,
      label: map['label'] as String,
      detail: map['detail'] as String,
      dateLabel: map['dateLabel'] as String,
      opacity: (map['opacity'] as num).toDouble(),
    );
  }
}

class TraceTemplate {
  const TraceTemplate({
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
    this.isPreloaded = true,
    this.isModified = false,
    this.version = 1,
  });

  final String id;
  final String institution;
  final String senderPattern;
  final TemplateIntent intent;
  final String accountTag;
  final String placeholderPattern;
  final String? regexPattern;
  final String? forcedCategory;
  final String? example;
  final String? confidence;
  final bool isPreloaded;
  final bool isModified;
  final int version;

  TraceTemplate copyWith({
    String? id,
    String? institution,
    String? senderPattern,
    TemplateIntent? intent,
    String? accountTag,
    String? placeholderPattern,
    String? regexPattern,
    String? forcedCategory,
    String? example,
    String? confidence,
    bool? isPreloaded,
    bool? isModified,
    int? version,
  }) {
    return TraceTemplate(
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
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'institution': institution,
      'senderPattern': senderPattern,
      'intent': intent.name,
      'accountTag': accountTag,
      'placeholderPattern': placeholderPattern,
      'regexPattern': regexPattern,
      'forcedCategory': forcedCategory,
      'example': example,
      'confidence': confidence,
      'isPreloaded': isPreloaded,
      'isModified': isModified,
      'version': version,
    };
  }

  factory TraceTemplate.fromMap(Map<String, dynamic> map) {
    return TraceTemplate(
      id: map['id'] as String,
      institution: map['institution'] as String,
      senderPattern: map['senderPattern'] as String,
      intent: TemplateIntent.values.byName(map['intent'] as String),
      accountTag: map['accountTag'] as String,
      placeholderPattern: map['placeholderPattern'] as String,
      regexPattern: map['regexPattern'] as String?,
      forcedCategory: map['forcedCategory'] as String?,
      example: map['example'] as String?,
      confidence: map['confidence'] as String?,
      isPreloaded: map['isPreloaded'] as bool? ?? true,
      isModified: map['isModified'] as bool? ?? false,
      version: map['version'] as int? ?? 1,
    );
  }
}

class TraceRawSms {
  const TraceRawSms({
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

  final String id;
  final String sender;
  final String snippet;
  final String body;
  final SmsStatus status;
  final String timeLabel;
  final DateTime receivedAt;
  final String templateId;
  final String stage;
  final String linkedTransactionId;

  TraceRawSms copyWith({
    String? id,
    String? sender,
    String? snippet,
    String? body,
    SmsStatus? status,
    String? timeLabel,
    DateTime? receivedAt,
    String? templateId,
    String? stage,
    String? linkedTransactionId,
  }) {
    return TraceRawSms(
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
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sender': sender,
      'snippet': snippet,
      'body': body,
      'status': status.name,
      'timeLabel': timeLabel,
      'receivedAt': receivedAt.toIso8601String(),
      'templateId': templateId,
      'stage': stage,
      'linkedTransactionId': linkedTransactionId,
    };
  }

  factory TraceRawSms.fromMap(Map<String, dynamic> map) {
    return TraceRawSms(
      id: map['id'] as String,
      sender: map['sender'] as String,
      snippet: map['snippet'] as String,
      body: map['body'] as String,
      status: SmsStatus.values.byName(map['status'] as String),
      timeLabel: map['timeLabel'] as String,
      receivedAt: DateTime.parse(
        map['receivedAt'] as String? ?? DateTime.now().toIso8601String(),
      ),
      templateId: map['templateId'] as String,
      stage: map['stage'] as String,
      linkedTransactionId: map['linkedTransactionId'] as String,
    );
  }
}
