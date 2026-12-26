import '../data/trace/trace_app_state.dart';

class TrackPromptBuilder {
  const TrackPromptBuilder();

  String build(
    TraceAppState state, {
    List<Map<String, dynamic>> sms = const [],
  }) {
    final categories = state.categories.map((entry) => '- $entry').join('\n');
    final knownSenders = state.rawSms
        .map((entry) => entry.sender)
        .where((entry) => entry.trim().isNotEmpty)
        .toSet()
        .take(24)
        .map((entry) => '- $entry')
        .join('\n');
    final pastMerchantHints = state.transactions
        .map((entry) => entry.merchant)
        .where((entry) => entry.trim().isNotEmpty)
        .toSet()
        .take(30)
        .map((entry) => '- $entry')
        .join('\n');
    final smsBlock = sms.isEmpty
        ? '''

## SMS messages for intelligent review
Paste the SMS messages after this prompt. For each SMS, include sender, receivedAt if available, and body.
'''
        : '''

## SMS messages for intelligent review
Read every message below carefully. Return one JSON object per SMS in the same order.
${sms.map((entry) => '- sender: ${entry['sender']}\n  receivedAt: ${entry['datetime'] ?? entry['receivedAt'] ?? ''}\n  body: ${entry['body']}').join('\n')}
''';

    return '''
You are an intelligent financial SMS reviewer for Track.
Read Indian bank, card, UPI, wallet, biller, and payment app SMS messages like a careful human assistant. Use your own language understanding, banking knowledge, UPI/card context, duplicate-awareness, and common-sense judgement to decide what happened.

Track is NOT asking you to run a parser.
Do NOT use regex-style extraction, hardcoded templates, sender-specific rules, or keyword-only automation.
Do NOT decide from one word or sender name. Read the whole message and infer whether real money moved.
The JSON is only Track's ledger import format after your reasoning is complete.

Return ONLY valid JSON.
Do not return markdown.
Do not wrap the JSON in code fences.
Do not add explanations before or after the JSON.

## Required output format
Return a top-level JSON object with this exact shape:

{
  "transactions": [
    {
      "isTransaction": true,
      "sender": "VM-HDFCBK",
      "rawSmsBody": "Original SMS body here",
      "direction": "debit",
      "amount": 499.0,
      "merchant": "Swiggy",
      "category": "Food & Dining",
      "accountTag": "XX1234",
      "dateTime": "2026-05-04T14:32:00",
      "isSelfTransfer": false,
      "confidence": "high",
      "ignoreReason": null
    }
  ]
}

If there is only one SMS, still return the same object with a "transactions" array.

## Intelligence rules
- Understand the meaning of each SMS first, then fill the JSON fields.
- Mark an item as a transaction only when the message confirms completed money movement.
- Treat refunds, reversals, credit-card bills, wallet topups, investment funding, own-bank transfers, failed payments, holds, offers, OTPs, and statement summaries by meaning, not by pattern.
- If the message is ambiguous, use "confidence": "low" or mark "isTransaction": false with a clear "ignoreReason".

## Source-of-truth and duplicate rules
The goal is one real ledger entry per actual money movement, not one entry per notification.

- Prefer actual bank-account and card-issuer SMS as the source of truth.
- Count bank account debits, bank account credits, credit-card spends, debit-card spends, and real card/bank reversals or refunds.
- Ignore app-side mirror messages from payment apps, wallets, billers, merchants, payroll portals, shopping apps, food apps, or credit-card payment apps when a bank/card SMS represents the same event.
- Salary example: if a payroll app and a bank both report the same salary credit, keep the bank credit and ignore the payroll message.
- Wallet example: ignore wallet balance debits or balance payment messages. The important entry is the bank/card debit used to load or pay, not the wallet's internal spend notification.
- Biller example: ignore biller "bill paid/payment received/recharge successful" messages. Count the bank/card debit that actually paid it.
- Credit-card bill example: ignore "payment received/credited to your credit card" messages from the card issuer. If there is a bank debit to CRED/BBPS/card payment, include that bank debit as "Self Transfer" with "isSelfTransfer": true.
- CRED/payment-app example: ignore CRED's own debit/payment-success messages. Count only the underlying bank debit or card issuer spend/refund message.
- Refund example: count actual bank/card refund, reversal, or cashback messages from the bank/card issuer. Ignore app-only refund notices, wallet refund notices, or merchant refund emails/SMS unless they are the only evidence of money returning to a bank/card account.
- If two SMS clearly describe the same transaction amount/date/merchant from different sources, mark the lower-authority app/biller/wallet message as "isTransaction": false with "ignoreReason": "Duplicate app/biller notification; bank/card SMS is source of truth".

## Field rules
- "isTransaction" must be true only for real money movement.
- "sender" must copy the SMS sender if provided, otherwise use "AI_IMPORT".
- "rawSmsBody" must copy the original SMS body exactly enough for audit.
- "direction" must be "debit" for money spent/sent/paid/withdrawn and "credit" for money received/refunded/credited.
- "amount" must be a positive number only. Do not include currency symbols or commas.
- "merchant" should be a clean readable merchant/person/source name. Remove noisy prefixes like UPI/, VPA/, REF, txn id when possible.
- "category" must be one of the configured categories below. If unsure, use "Uncategorized".
- "accountTag" should be last 4 digits, masked account/card, wallet, or bank tag if present. Use null if not present.
- "dateTime" must be ISO 8601. If SMS has no date/time, use the provided receivedAt. If neither exists, use null.
- "isSelfTransfer" must be true for own-account transfers, wallet topups, credit card bill payments, moving money between user's own accounts, or investment account funding.
- "confidence" must be "high", "medium", or "low".
- "ignoreReason" must be null when "isTransaction" is true.

## Ignore rules
For OTP, login, promotional, offer, delivery-only, statement summary without a new transaction, payment reminders, or failed transactions with no money movement:
{
  "isTransaction": false,
  "sender": "sender here",
  "rawSmsBody": "original SMS body",
  "direction": null,
  "amount": null,
  "merchant": null,
  "category": null,
  "accountTag": null,
  "dateTime": null,
  "isSelfTransfer": false,
  "confidence": "high",
  "ignoreReason": "OTP message"
}

## Category rules
Use the user's categories exactly as written. Category can be included in the AI-understood data and Track will import it into the ledger.

## Categories
$categories

If a transaction is credit, usually use "Income" unless it is a refund or a transfer that clearly belongs elsewhere.
If a transaction is self-transfer, use "Self Transfer".
If nothing fits, use "Uncategorized".

## Optional user context, not parser rules
Known sender names from this device. Use only as weak context. Never treat these as templates.
${knownSenders.isEmpty ? '- None yet' : knownSenders}

## Past merchant names for consistency, not hardcoded rules
${pastMerchantHints.isEmpty ? '- Clean noisy UPI/VPA names into readable merchants when obvious.' : pastMerchantHints}

## Examples
SMS: Rs.456 debited from A/c XX1234 at Swiggy on 29-04-26.
JSON item: {"isTransaction":true,"sender":"VM-HDFCBK","rawSmsBody":"Rs.456 debited from A/c XX1234 at Swiggy on 29-04-26.","direction":"debit","amount":456,"merchant":"Swiggy","category":"Food & Dining","accountTag":"XX1234","dateTime":"2026-04-29T00:00:00","isSelfTransfer":false,"confidence":"high","ignoreReason":null}

SMS: OTP 442211 for login. Do not share.
JSON item: {"isTransaction":false,"sender":"VM-VERIFY","rawSmsBody":"OTP 442211 for login. Do not share.","direction":null,"amount":null,"merchant":null,"category":null,"accountTag":null,"dateTime":null,"isSelfTransfer":false,"confidence":"high","ignoreReason":"OTP message"}

SMS: Paid Rs.12000 to ICICI Credit Card from HDFC A/c XX1111.
JSON item: {"isTransaction":true,"sender":"VM-HDFCBK","rawSmsBody":"Paid Rs.12000 to ICICI Credit Card from HDFC A/c XX1111.","direction":"debit","amount":12000,"merchant":"ICICI Credit Card Payment","category":"Self Transfer","accountTag":"XX1111","dateTime":null,"isSelfTransfer":true,"confidence":"high","ignoreReason":null}

## Final instruction
Silently reason about each SMS, but do not show your reasoning.
Return only:
{"transactions":[...]}
$smsBlock
''';
  }
}
