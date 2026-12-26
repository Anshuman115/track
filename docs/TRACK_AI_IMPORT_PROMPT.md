# AI import format

Track can add transactions from JSON that an AI chat returns. Track never calls
an AI service. You copy the prompt, paste it into a chat yourself, and paste the
answer back.

Get the prompt inside the app with the **+** button on Home. It holds your
categories and the bank SMS from the dates you choose. The text is built in
`lib/ai/track_prompt_builder.dart`.

## What Track expects back

```json
{
  "transactions": [
    {
      "isTransaction": true,
      "sender": "VM-HDFCBK",
      "rawSmsBody": "Original SMS body",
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
```

## Rules

- `amount` is a number above zero. Track saves whole rupees.
- `direction` is `debit` or `credit`.
- `category` should be one of your categories.
- `dateTime` is ISO 8601. Without it, Track uses the time of the SMS.
- `rawSmsBody` should be the original message. Track uses it to link the entry to
  the SMS it already holds and to skip duplicates.
- Items with `isTransaction: false` are counted as ignored and not saved.
- An item with a mistake is skipped and counted. The valid items are still added.
