import 'safe_to_spend.dart';

enum Verdict { yes, careful, no }

/// Why the verdict, one per line of text in the answer.
enum AffordReason { short, overBudget, envelope, overToday, fits }

/// The answer to "can I afford it?". [millimes] is the figure the why line
/// shows: what is left (short), the overrun (overBudget), the envelope's cash
/// (envelope) or what is left of today's safe to spend after buying
/// (overToday, fits; negative when it goes over).
class Affordability {
  const Affordability(
    this.verdict,
    this.reason,
    this.millimes, [
    this.envelope,
  ]);

  final Verdict verdict;
  final AffordReason reason;
  final int millimes;
  final String? envelope;
}

/// Checks a purchase of [amount] millimes against this month, first rule wins:
/// no if it costs more than what is left after bills; careful if it breaks
/// the month's [budget] (0 means none); yes if one of [envelopes] (name ->
/// cash left) covers it; careful if above today's safe to spend; else yes.
Affordability canIAfford({
  required int amount,
  required DateTime today,
  required int income,
  required int spent,
  required int upcomingBills,
  int spentToday = 0,
  int budget = 0,
  Map<String, int> envelopes = const {},
}) {
  final left = income - spent - upcomingBills;
  if (amount > left) {
    return Affordability(Verdict.no, AffordReason.short, left < 0 ? 0 : left);
  }
  if (budget > 0 && spent + amount > budget) {
    return Affordability(
      Verdict.careful,
      AffordReason.overBudget,
      spent + amount - budget,
    );
  }
  for (final e in envelopes.entries) {
    if (e.value >= amount) {
      return Affordability(Verdict.yes, AffordReason.envelope, e.value, e.key);
    }
  }
  // Bought today, so it comes off today's safe to spend in full.
  int perDay(int extra) => safeToSpendToday(
    today: today,
    income: income,
    spent: spent + extra,
    spentToday: spentToday + extra,
    upcomingBills: upcomingBills,
  );
  final after = perDay(amount);
  return amount > perDay(0)
      ? Affordability(Verdict.careful, AffordReason.overToday, after)
      : Affordability(Verdict.yes, AffordReason.fits, after);
}
