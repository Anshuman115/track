import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:track_app/ai/track_json_importer.dart';
import 'package:track_app/ai/track_sms_filter.dart';
import 'package:track_app/data/hive/hive_service.dart';
import 'package:track_app/data/trace/trace_app_state.dart';
import 'package:track_app/data/trace/trace_models.dart';
import 'package:track_app/features/settings/data/trace_template_store_repository.dart';
import 'package:track_app/pipeline/step0_normalizer.dart';
import 'package:track_app/pipeline/trace_sms_pipeline.dart';

// All messages here are invented.
void main() {
  final source = File('assets/templates.json').readAsStringSync();
  final templates = TraceTemplateStoreRepository(
    HiveService.instance,
  ).parseJsonString(source);

  TraceSmsPipelineResult parse(String sender, String body) =>
      const TraceSmsPipeline().process(
        input: TraceSmsInput(
          sender: sender,
          body: body,
          receivedAt: DateTime(2026, 6, 5, 12),
          smsId: smsIdForBody(body),
          source: 'sms',
        ),
        templates: templates,
        existingTransactions: const [],
      );

  test('every bundled example is read by its own bank', () {
    final institutions =
        (jsonDecode(source) as Map<String, dynamic>)['institutions'] as List;
    for (final institution in institutions.cast<Map<String, dynamic>>()) {
      final sender = 'VM-${(institution['senders'] as List).first}';
      for (final template
          in (institution['templates'] as List).cast<Map<String, dynamic>>()) {
        final example = template['example'] as String;
        final amount = RegExp(r'(\d+)\.00').firstMatch(example)!.group(1)!;
        final result = parse(sender, example);
        final foreign = example.contains('USD');
        final expected = foreign
            ? SmsStatus.unrecognized
            : template['intent'] == 'IGNORE'
            ? SmsStatus.ignored
            : SmsStatus.parsed;
        expect(result.status, expected, reason: '${template['id']}');
        if (expected != SmsStatus.parsed) continue;
        expect(
          result.transaction!.amount,
          int.parse(amount),
          reason: '${template['id']}',
        );
        expect(
          result.transaction!.direction.name.toUpperCase(),
          template['intent'],
          reason: '${template['id']}',
        );
      }
    }
  });

  test('a merchant at the end of a template is read in full', () {
    final result = parse(
      'VM-ICICIT',
      'ICICI Bank Account XX1234 credited:Rs. 1,594.00 on 05-Jun-26 Info '
          'Acme Payroll. Call 1800 for help.',
    );
    expect(result.groups['merchant'], 'Acme Payroll');
    expect(result.transaction!.amount, 1594);
  });

  test('a dollar spend is never saved as rupees', () {
    final result = parse(
      'VM-ICICIT',
      'USD 12.00 spent using ICICI Bank Card XX1234 on 05-Jun-26 on Sample '
          'Cloud. Avl Limit: INR 50,000.00',
    );
    expect(result.stage, 'foreign_currency');
    expect(result.transaction, isNull);
  });

  group('TrackSmsFilter', () {
    bool keep(String sender, String body) =>
        const TrackSmsFilter().shouldKeep({'sender': sender, 'body': body});

    test('keeps money messages', () {
      expect(
        keep(
          'VM-HDFCBK',
          'Rs.199 without OTP/PIN HDFC Bank Card x1234 At Shop',
        ),
        isTrue,
      );
      expect(
        keep('AX-ICICIT', 'Rs 500 debited from Acct. Never share OTP.'),
        isTrue,
      );
      expect(keep('VM-SBICRD', '₹1,250.50 spent at Corner Cafe'), isTrue);
    });

    test('drops OTPs, chats and messages without an amount', () {
      expect(
        keep('VM-HDFCBK', '482913 is your OTP for txn of Rs.500 at Shop'),
        isFalse,
      );
      expect(
        keep('VM-HDFCBK', 'OTP is 482913. Amount paid Rs 500 at Shop.'),
        isFalse,
      );
      expect(keep('+91 90000 00000', 'I sent you Rs 500'), isFalse);
      expect(keep('VM-SHOPIN', 'Your parcel is out for delivery'), isFalse);
    });
  });

  group('TrackJsonImporter', () {
    const body = 'INR 640.00 spent somewhere new at Corner Cafe';
    final receivedAt = DateTime(2026, 6, 5, 12);

    TraceRawSms stored({String linked = ''}) => TraceRawSms(
      id: smsIdForBody(body),
      sender: 'VM-NEWBNK',
      snippet: body,
      body: body,
      status: SmsStatus.unrecognized,
      timeLabel: '12:00',
      receivedAt: receivedAt,
      templateId: '',
      stage: 'institution_lookup',
      linkedTransactionId: linked,
    );

    TraceAppState state({
      List<TraceTransaction> transactions = const [],
      List<TraceRawSms> rawSms = const [],
    }) => TraceAppState(
      transactions: transactions,
      corrections: const [],
      templates: const [],
      rawSms: rawSms,
      categories: const ['Food & Dining', 'Uncategorized'],
    );

    String json(List<Map<String, dynamic>> items) =>
        jsonEncode({'transactions': items});

    final entry = {
      'isTransaction': true,
      'sender': 'VM-NEWBNK',
      'rawSmsBody': '  INR 640.00 spent  somewhere new at Corner Cafe ',
      'direction': 'debit',
      'amount': 640,
      'merchant': 'Corner Cafe',
      'category': 'Food & Dining',
      'dateTime': null,
    };

    test('links the entry to the SMS Track already holds', () {
      final result = const TrackJsonImporter().importJson(
        jsonString: json([entry]),
        state: state(rawSms: [stored()]),
      );
      expect(result.added, 1);
      expect(result.rawSms.single.id, smsIdForBody(body));
      expect(result.transactions.single.dateTime, receivedAt);
    });

    test('importing the same JSON twice adds nothing', () {
      final first = const TrackJsonImporter().importJson(
        jsonString: json([entry, entry]),
        state: state(rawSms: [stored()]),
      );
      expect(first.added, 1);
      expect(first.skippedDuplicates, 1);
      final second = const TrackJsonImporter().importJson(
        jsonString: json([entry]),
        state: state(transactions: first.transactions, rawSms: first.rawSms),
      );
      expect(second.added, 0);
      expect(second.skippedDuplicates, 1);
    });

    test('reports a missing amount and keeps the valid entries', () {
      final result = const TrackJsonImporter().importJson(
        jsonString: json([
          {...entry, 'amount': null},
          {'isTransaction': false, 'ignoreReason': 'OTP message'},
          entry,
        ]),
        state: state(),
      );
      expect(result.added, 1);
      expect(result.skippedIgnored, 1);
      expect(result.errors, hasLength(1));
    });
  });
}
