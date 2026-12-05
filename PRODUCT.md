# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

One Masrouf design language on Android and iOS (Flutter), not a per-OS adaptation. iOS ships the same look; native behaviour (back gesture, keyboards, safe areas, permission sheets) stays native on each.

## Users

Students and young adults in Tunisia, roughly 18 to 25. Money comes as a scholarship (bourse), pocket money, or a first small income, often irregular. They pay in cash, by card, and through wallets like D17 and Flouci. They check and log spending on the phone, many times a day, in short moments: after paying for a coffee, a louage, a phone top-up.

The job: know how much they can still spend today without running out before the next money arrives, and stop money from disappearing without a trace.

## Product Purpose

Masrouf ("pocket money" / "spending" in Tunisian Arabic) is a budgeting app that makes logging spending almost effortless and turns it into one clear daily answer: what is safe to spend today. Success is a user who logs most of their spending, opens the app before buying, and ends the month without running dry.

## Positioning

Built for how money actually moves in Tunisia, which global budgeting apps don't model:
- Amounts in TND with millimes (3 decimals), cash-heavy life, D17/Flouci and bank SMS capture.
- Darija, Arabic (right-to-left) and French as first-class languages; voice entry understands Darija.
- Tunisian life rhythms: bourse and payday, Ramadan, Eid al-Adha, back to school, summer.
- Cash envelopes, shared costs with roommates or family, and a "can I afford it?" answer before buying.

## Operating Context

- One-handed use on mid-range Android phones, often outdoors, often on mobile data or offline. Data is saved on the phone first and synced later.
- Most sessions are under 30 seconds: log an expense, check safe-to-spend, ask "can I afford it?".
- Longer sessions: month review (Wrapped recap), budgets per category, recurring bills, shared budgets.
- Language follows the phone (fr/ar/en), French when unsupported. Western digits in every language.

## Capabilities and Constraints

- Features on main: transactions (manual, receipt scan with on-device OCR, bank SMS share), categories, monthly budgets, recurring income and bills with reminders, safe-to-spend dashboard, cash envelopes, can-I-afford-it, seasonal plans, shared budgets and splitting, onboarding, student mode and currency choice, a pet companion, monthly Wrapped recap, offline-first local database with sync status, AI chat and voice entry (server side, needs keys).
- Money is integer millimes, formatted by `formatAmount()`; never floats.
- Stack: Flutter, Riverpod, go_router; strings in `lib/l10n/app_{fr,ar,en}.arb` (French is the template).
- Every layout must mirror correctly in Arabic (RTL).
- Undecided: app icon and logo, whether the pet companion stays a core feature.

## Brand Commitments

Name: Masrouf / مصروف. Nothing visual is fixed: palette, type and components are open for the redesign (owner, 2026-12-05).

## Evidence on Hand

- The running app (debug build) and its screens in `lib/features/`.
- No real user research, testimonials, store listing, or logo yet. Do not invent any.
- Fonts on hand: Tajawal (Arabic, SIL OFL, `assets/fonts/`).

## Product Principles

1. The daily answer first: safe-to-spend today is the one number that matters; everything else supports it.
2. Logging must cost seconds: any expense in three taps or one voice line, never a form marathon.
3. Speak like a Tunisian friend, not a bank: plain words, the user's language, no finance jargon.
4. Honest, never shaming: show limits and overspending clearly, without guilt or alarm.
5. Works without the network: nothing the user typed is ever lost.

## Accessibility & Inclusion

- Readable outdoors on mid-range screens: strong contrast (WCAG AA minimum), large touch targets.
- Arabic RTL and Latin scripts at equal quality; numbers stay Western digits.
- Respect the system text size and reduced-motion settings.
