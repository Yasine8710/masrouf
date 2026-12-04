# SMS capture (Android, #18)

## Route: share-to-app, no SMS permission

The user long-presses a bank or wallet SMS, taps Share, and picks Masrouf.
The app opens a new transaction prefilled by `lib/features/sms/sms_parser.dart`
(amount, income or expense, merchant as the note, date). Nothing is saved until
the user picks a category and taps Save.

Why not READ_SMS / RECEIVE_SMS: Google Play restricts them. An app must be the
user's default SMS handler before asking for them, other uses need a Play
Console declaration that Google reviews case by case, and using other APIs to
derive SMS data is not allowed. A budget app that is not an SMS app should not
count on an exception. A notification listener that reads SMS notifications
risks the same "derive SMS data" rule, so it is not used either.

Sources:
- https://support.google.com/googleplay/android-developer/answer/10208820
- https://support.google.com/googleplay/android-developer/answer/9047303
- https://developer.android.com/guide/topics/permissions/default-handlers

## Sample formats (illustrative, not real messages)

These are made up to match the usual shape of Tunisian bank, D17 and Flouci
messages. They are the parser test cases (`test/features/sms_parser_test.dart`).
Replace them with real, anonymised messages when we have them.

| Source | Sample |
|---|---|
| Bank card (FR) | `BIAT: Votre carte ****1234 a ete debitee de 45,500 TND chez CARREFOUR LA MARSA le 03/12/2026 a 14:22.` |
| Bank card (EN) | `Your card ending 1234 was debited TND 8.5 at SHELL LAC 2 on 01/12/26.` |
| D17 | `D17: Paiement de 12.000 DT chez MONOPRIX le 04/12/2026 a 09:15. Solde: 88,000 DT` |
| Flouci | `Flouci: Vous avez reçu 50,000 TND de Ahmed B. le 05/12/2026` |
| Bank (AR) | `تم خصم 30.000 د.ت من حسابك لدى OOREDOO بتاريخ 02/12/2026` |

Parser rules: first TND/DT/DTN/د.ت amount (up to 3 decimals), income when the
text says crédité, reçu, versement, received, credited or إيداع; merchant after
chez, at, auprès de, de, from, to, vers or لدى; first valid dd/mm/yyyy date.
