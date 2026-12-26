<p align="center"><img src="docs/icon.png" width="96" alt=""></p>
<h1 align="center">Track</h1>
<p align="center">A private spending ledger built from your bank SMS. For Android, for banks in India.</p>
<p align="center">
  <a href="https://github.com/Anshuman115/track/releases/latest"><b>Download the APK</b></a>
</p>

Banks in India send an SMS for almost every payment. Track reads those messages on your phone and turns them into a ledger. You see what you spent this month, where it went and what needs a second look. The app has no internet permission.

![The month view, the ledger and the correction queue](docs/ledger.webp)

![Choosing how much SMS history to import, the result, and the AI JSON import](docs/import.webp)

The screenshots show sample data.

## What it does

- **Imports your bank SMS.** Pick 1 month, 3 months, 6 months, 12 months or everything. New messages are added as they arrive. If Track is closed, they wait in a queue and are added when you open it.
- **Shows the month.** Total spent, money received and spending by category. Card bill payments and moves between your own accounts can be marked as self transfers, so they do not count as spending.
- **Asks when it is unsure.** The correction queue holds entries with no category and entries that look like duplicates. Fix one, split it with friends or into EMIs, or delete it.
- **Lets you teach it.** Parser Labs shows the 67 templates that come with the app. Edit one or add your own for a bank Track does not know.
- **Accepts AI JSON.** For messages the templates miss, Track can prepare a prompt with your bank SMS. You paste it into an AI chat yourself and paste the JSON answer back. The format is in [docs/TRACK_AI_IMPORT_PROMPT.md](docs/TRACK_AI_IMPORT_PROMPT.md).

Templates cover some messages from Slice, HDFC Bank, IDFC FIRST, IndusInd, SBI Card, HSBC, ICICI, Axis, AU, Jupiter, Kotak, Central Bank of India, Federal Bank, HDFC Mutual Fund, Income Tax refunds and Amazon Pay.

## Install

Needs Android 7 or newer.

1. Download `Track-1.0.0.apk` from the [latest release](https://github.com/Anshuman115/track/releases/latest) and open it.
2. Allow installs from your browser or file manager if Android asks.
3. Follow the first start. If Android blocks the SMS permission, open App info for Track, choose the menu in the corner and allow restricted settings. Android can do this to apps from outside the Play Store.

You can skip SMS access. Then you add entries by hand or from AI JSON.

The APK is signed with this certificate. Check it with `apksigner verify --print-certs`.

```
SHA-256 8dbba49d70cbd8378b96219fb8052e6952774b2161d6fefd342d04d9f0e5a455
```

## How it works

```mermaid
flowchart TD
    A[SMS inbox] -->|import you start| C[Kotlin SMS code]
    B[New SMS] --> C
    C -->|app closed| Q[(Pending queue)]
    Q -->|next open| F
    C --> F{Filter}
    F -->|OTP, chat, no amount| X[Dropped, not stored]
    F --> P[Template parser]
    T[Templates in the app, plus your edits] --> P
    P -->|match| L[(Ledger, SQLite)]
    P -->|no match| R[Kept as not recognised]
    L -->|no category or possible duplicate| K[Correction queue]
    K -->|you fix it| L
    R -->|you copy a prompt and paste JSON back| L
    L --> H[Month view and ledger]
```

The Kotlin side reads the inbox and receives new messages. It passes them to the Flutter side over a method channel. A filter drops one-time passwords, chats from phone numbers and anything without an amount before it is saved.

The parser finds the bank from the sender name, then tries that bank's templates. A template is a message with slots, such as `{amount}` and `{merchant}`. The first match gives the amount, direction, merchant and account. Offers and balance notices have templates that tell Track to ignore them. A message with no match is kept, so you can write a template for it or use the AI import.

Each SMS gets an id from its text, so importing the same inbox twice does not add it twice. When templates change, Track reads the stored messages again. It leaves alone the entries you edited, typed or imported.

## Privacy

- **On the phone:** the ledger, the money messages Track keeps, your categories and your template edits. They sit in the app's private storage and are left out of Android backup. The database is not encrypted by the app, so it is as safe as your phone's lock.
- **Leaves the phone:** nothing by itself. The release has no internet permission, no account and no analytics.
- **When you copy or share:** Export Data puts the whole ledger on the clipboard, with the SMS text. The AI import puts a prompt with your bank SMS on the clipboard and in a file you can share. An AI service you paste it into can read those messages. OTPs and chats from phone numbers are left out.
- **Permissions:** read and receive SMS, notifications and vibrate.

Clear All Data in Settings deletes everything Track stored.

## Build it yourself

The project uses Flutter 3.50.4 through [FVM](https://fvm.app), Gradle 9.5.0, Android Gradle plugin 9.3.1, Kotlin 2.4.20 and JDK 21.

```sh
fvm install
fvm flutter pub get
fvm flutter analyze
fvm flutter test
fvm flutter build apk --release --target-platform android-arm64,android-arm
```

The APK lands in `build/app/outputs/flutter-apk/app-release.apk`. To sign it with your own key, create `android/key.properties` with `storeFile`, `storePassword`, `keyAlias` and `keyPassword`, or point `ANDROID_KEY_PROPERTIES` at such a file. Without either, the release build uses the debug key.

- `lib/pipeline/`: the parser, one file per step
- `lib/data/`: database and app state
- `lib/ai/`: SMS filter, prompt and JSON import
- `assets/templates.json`: the bundled templates, with invented examples
- `android/app/src/main/kotlin/`: SMS import and receiver

## Known limits

- Android only.
- Banks change their wording. A new wording needs a new template.
- Amounts are saved in whole rupees. Messages in another currency are not added.
- Two different payments with exactly the same SMS text count as one.
- A warning you dismiss in the correction queue can come back after other changes to the ledger.
- Tested with invented messages on an Android 17 emulator, not with every bank's real messages.

## License

Not chosen yet. Track is not connected to any bank or company named here.
