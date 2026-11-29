# Trazo: Project Context

> AI assistants: read this file in full before every task. Also read `DESIGN_SPEC.md` and look at the images in `/design` before building or changing any UI.

## 1. Project summary

**Name:** Trazo (Spanish for "trace" or "stroke": tracing where money goes)
**Tagline:** A privacy-first expense tracker that reads payment screenshots on-device.
**Type:** Solo semester project, Mobile Application Development (Flutter)
**Student:** Zaran Haider Shah, FA24-BCS-212, Class 5C
**Duration:** 10 weeks

Trazo is a Flutter mobile app. The user makes a payment in a bank or wallet app, takes a screenshot of the receipt, and shares it to Trazo. The app reads the screenshot on the device with OCR, extracts the amount, date, merchant and reference number, shows them on an editable confirmation screen, and saves them in an encrypted local database. It also tracks bills still to be paid and shows a spending summary.

## 2. Problem being solved

1. Manual entry is tiring, so people abandon expense apps.
2. Automation usually costs privacy (bank access, SMS permission, cloud storage).
3. Payment records are scattered across different bank and wallet apps.
4. Upcoming bills are tracked separately from completed payments.
5. A simple app lock does not protect the stored data itself.

## 3. Objectives

1. Extract transaction details from shared payment screenshots using on-device OCR.
2. Let the user review and correct extracted data before it is saved.
3. Track payments done and payments to do, with reminders.
4. Protect data with Google sign-in (identity), biometric or PIN unlock, and an encrypted local database.
5. Show a clear spending summary by category and over time.
6. Document limitations honestly and propose realistic future work.

## 4. Scope

### In scope
- Receiving screenshots through the system share menu (including multiple images) and a gallery picker
- On-device text recognition and rule-based parsing for **two or three selected payment apps**: `[TO FILL: names of the supported apps]`
- Generic fallback parser
- Manual transaction entry
- Categories, search and filters
- Bills to pay with reminders and recurring bills
- Dashboard with charts
- Encrypted export and restore
- Duplicate detection

### Out of scope (future work)
- Real bank or payment integration
- Reading SMS or notifications
- Cloud multi-device sync
- Machine-learning categorization
- Verifying that a payment really happened
- Detecting edited or fake screenshots

## 5. Platform and technology

| Purpose | Tool |
|---|---|
| Framework | Flutter (Dart), Android first |
| State management | Riverpod |
| OCR | `google_mlkit_text_recognition` (on-device) |
| Receiving screenshots | `receive_sharing_intent` |
| Identity | firebase_auth with Google Sign-In and email/password (identity only) |
| Biometrics | `local_auth` |
| Secure storage | `flutter_secure_storage` |
| Database | SQLite with SQLCipher encryption |
| Charts | `fl_chart` |
| Reminders | `flutter_local_notifications` |
| Export | `pdf` and file-picking packages, plus encryption for backups |

## 6. Architecture

Layered structure:

- **Presentation** (`lib/presentation/`): screens, widgets, theme. State via Riverpod providers.
- **Domain** (`lib/domain/`): Transaction, Bill, Category models; the `ReceiptParser` interface; validation and duplicate rules.
- **Data** (`lib/data/`): encrypted SQLite repositories, secure key store, export service.
- **Services** (`lib/services/`): ML Kit OCR, share intent receiver, biometric authentication, local notifications.

Suggested layout:

```
lib/
  main.dart
  presentation/
    theme/
    widgets/
    screens/
  domain/
    models/
    parsing/
    validation/
  data/
    database/
    repositories/
    security/
    export/
  services/
```

## 7. Main workflow

1. The user pays in a bank or wallet app and takes a screenshot.
2. The user shares the screenshot to Trazo.
3. Trazo runs on-device OCR and identifies the source app from keywords on the receipt.
4. The matching parser extracts amount, date, merchant and reference number.
5. The confirmation screen shows the fields pre-filled and editable.
6. The user confirms, and the transaction is saved in the encrypted database.
7. If the transaction matches a pending bill, Trazo offers to mark that bill as paid.

## 8. Modules and features

| Module | Features |
|---|---|
| Authentication | Google or email/password sign-in once; PIN set after first login; PIN (with optional biometric) required on every app reopen; auto-lock after inactivity; forgot-PIN recovery by re-authenticating |
| Screenshot capture | Share intent, multi-image sharing, gallery picker |
| OCR and parsing | On-device text recognition, per-app parsers, generic fallback |
| Confirmation | Editable fields, validation, low-confidence highlighting |
| Transactions | Add, edit, delete, search, filter by date, category, amount |
| Categories | Suggested from merchant keywords, remembered after user corrections |
| Payments to do | Bills with due date and amount, reminders, recurring bills, mark as paid |
| Dashboard | Monthly total, category chart, spending trend, pending bills |
| Data safety | Duplicate detection, encrypted export and restore |

## 9. Database design

- **transactions:** id, amount, date, merchant, category_id, reference_id, source_app, note, fingerprint, created_at
- **bills:** id, title, payee, amount, due_date, recurrence, status, linked_transaction_id
- **categories:** id, name, icon, color
- **merchant_category_map:** merchant, category_id (stores user corrections)
- **settings:** auto-lock time, currency, reminder preferences

**Fingerprint:** built from the reference ID, or from amount + date + normalized merchant when there is no reference ID. Used for duplicate detection.

Default categories: Food, Transport, Bills, Shopping, Health, Education, Entertainment, Other.

## 10. Parsing design

```dart
abstract class ReceiptParser {
  bool canParse(String text);        // detects the source app
  ParsedReceipt? parse(String text); // amount, date, merchant, referenceId
}
```

- One parser class per supported payment app, using keyword rules such as "Amount", "Paid to", "Transaction ID".
- `ParserRegistry` selects the parser whose `canParse` matches.
- `GenericFallbackParser` is used when no parser matches: it takes the largest currency-looking number as the amount and any date it finds, and marks other fields as missing with low confidence.
- Each parsed field carries a confidence level so the confirmation screen can highlight uncertain fields.
- Adding a new payment app must not require changes outside the parser layer.

## 11. Security design

1. Google and email/password sign-in are used for identity only. Sign-in happens once per account; the Firebase session persists across app restarts.
2. A random encryption key is generated on first launch and kept in the platform secure keystore.
3. The database is encrypted, and the key is released only after biometric or PIN authentication.
4. The app auto-locks after a short time in the background, and the app preview is hidden in the recent-apps view.
5. OCR runs on the device, so screenshots are never uploaded.
6. Backups are encrypted with a password chosen by the user.
7. PIN fallback exists for devices without biometrics.
8. After sign-in and PIN setup, every cold start and every return from the background beyond the auto-lock time shows the PIN screen, never the login screen. The login screen appears only when no account is signed in.

## 12. Hard rules (never violate)

1. OCR output is **never saved** without the user confirming it on the confirmation screen.
2. Transactions stay in the local encrypted database. Nothing financial goes to Firebase or any server. Sign-in is identity only (Google or email/password).
3. The database key is released only after successful unlock.
4. Parsers are separated per app behind the `ReceiptParser` interface, with the generic fallback always available.
5. Duplicates trigger a warning that the user can override. Never block or discard silently.
6. Validation: amount must be above zero, date must not be in the future, merchant is required.
7. Screenshots are never uploaded anywhere.
8. Trazo is a personal record, not proof of payment. Do not claim otherwise in the UI or docs.
9. The UI follows `DESIGN_SPEC.md` and the images in `/design`.
10. The DB key is independent of the PIN, so a PIN reset never loses data. The app records the owner account id; a different account on the same device must be warned and offered an erase before use.

## 13. UI design

The UI design was created by the student and is provided as images in the `/design` folder. `DESIGN_SPEC.md` (generated from those images) is the source of truth for colors, typography, spacing, components and navigation. If a needed screen is missing from the design (for example the lock screen, empty states, the duplicate-warning dialog, export/restore), design it in the same visual style and say so.

## 14. Build plan: 5 sequential modules (10 weeks)

1. **Foundation and Security (Weeks 1-2):** project setup, theme and shared widgets, Google sign-in, encrypted database, biometric/PIN lock, auto-lock, settings.
2. **Transaction Core and Screenshot Intake (Weeks 3-4):** manual transactions, categories, list with search and filters, share intent, OCR with raw-text debug screen.
3. **Parsing and Data Intelligence (Weeks 5-6):** parser framework, one parser per app, generic fallback, confirmation screen, duplicate detection, merchant-category memory.
4. **Bills, Dashboard and Data Safety (Weeks 7-8):** bills and recurrence, reminders, auto-match to transactions, dashboard charts, encrypted export and restore.
5. **Testing, Polish and Delivery (Weeks 9-10):** OCR accuracy test, security checks, usability test, device testing, UI polish, documentation, demo. No new features.

If time runs short, cut in this order and keep Module 3 intact: PDF report and dark mode, a third supported app, recurring bills, the dashboard trend chart.

## 15. Testing plan

- **OCR accuracy:** at least 30 real screenshots per supported app; record which fields are extracted correctly and report honestly.
- **Unit tests:** parsers, validation rules, duplicate detection, dashboard calculations, export round-trip.
- **Security checks:** the database file cannot be opened without the key; the lock triggers after inactivity.
- **Usability test:** 5 to 10 classmates complete share, confirm and save.
- **Device testing:** at least two Android versions and screen sizes.

## 16. Risks and mitigation

| Risk | Mitigation |
|---|---|
| OCR misreads values | Mandatory confirmation screen and validation |
| Payment app layouts change | Parsers separated per app; fallback always available |
| Time shortage | Core features first; extras only after the core works |
| Biometrics unavailable | PIN fallback |
| Data loss when phone is lost | Encrypted export and restore |

## 17. Known limitations

1. OCR accuracy depends on image quality, so all extracted data must be confirmed.
2. Only a limited number of payment apps are supported.
3. Screenshots can be edited, so Trazo is a personal record and not proof of payment.
4. There is no real bank integration (requires licensed APIs).
5. There is no automatic multi-device sync, so data can be lost without a backup.

## 18. Future scope

- Machine-learning categorization trained on user corrections
- Downloadable parser rules for more banks and wallets
- Encrypted cloud backup and multi-device sync
- Shared expenses and bill splitting
- Budget limits with spending alerts
- Multiple currencies
- Detection of edited or fake screenshots

## 19. Working rules for the AI assistant

- Do one task at a time. Keep files small and focused.
- Follow the folder structure in section 6.
- Add comments on non-obvious logic (OCR parsing, encryption, fingerprinting).
- Run `flutter analyze` and `flutter test` after changes and report the results.
- After each task, tell me exactly what to test on a real device.
- Never invent test results, accuracy numbers or usability feedback. Use only what I provide.
- Never write parsers without real OCR text samples from me.
- When I ask, explain code and data flow simply enough that I can present it to my teacher.
