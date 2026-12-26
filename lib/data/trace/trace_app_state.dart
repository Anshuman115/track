import 'trace_models.dart';

class TraceAppState {
  const TraceAppState({
    required this.transactions,
    required this.corrections,
    required this.templates,
    required this.rawSms,
    required this.categories,
  });

  final List<TraceTransaction> transactions;
  final List<TraceCorrection> corrections;
  final List<TraceTemplate> templates;
  final List<TraceRawSms> rawSms;
  final List<String> categories;

  Map<String, dynamic> toMap() {
    return {
      'transactions': transactions.map((entry) => entry.toMap()).toList(),
      'corrections': corrections.map((entry) => entry.toMap()).toList(),
      'templates': templates.map((entry) => entry.toMap()).toList(),
      'rawSms': rawSms.map((entry) => entry.toMap()).toList(),
      'categories': categories,
    };
  }

  factory TraceAppState.fromMap(Map<String, dynamic> map) {
    return TraceAppState(
      transactions: (map['transactions'] as List<dynamic>? ?? const [])
          .map(
            (entry) => TraceTransaction.fromMap(
              Map<String, dynamic>.from(entry as Map),
            ),
          )
          .toList(),
      corrections: (map['corrections'] as List<dynamic>? ?? const [])
          .map(
            (entry) => TraceCorrection.fromMap(
              Map<String, dynamic>.from(entry as Map),
            ),
          )
          .toList(),
      templates: (map['templates'] as List<dynamic>? ?? const [])
          .map(
            (entry) =>
                TraceTemplate.fromMap(Map<String, dynamic>.from(entry as Map)),
          )
          .toList(),
      rawSms: (map['rawSms'] as List<dynamic>? ?? const [])
          .map(
            (entry) =>
                TraceRawSms.fromMap(Map<String, dynamic>.from(entry as Map)),
          )
          .toList(),
      categories: (map['categories'] as List<dynamic>? ?? const [])
          .map((entry) => entry.toString())
          .toList(),
    );
  }

  TraceAppState copyWith({
    List<TraceTransaction>? transactions,
    List<TraceCorrection>? corrections,
    List<TraceTemplate>? templates,
    List<TraceRawSms>? rawSms,
    List<String>? categories,
  }) {
    return TraceAppState(
      transactions: transactions ?? this.transactions,
      corrections: corrections ?? this.corrections,
      templates: templates ?? this.templates,
      rawSms: rawSms ?? this.rawSms,
      categories: categories ?? this.categories,
    );
  }
}
