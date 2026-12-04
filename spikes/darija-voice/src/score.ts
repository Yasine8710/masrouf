// Scoring for the spike: word error rate of transcripts, and how many fields of
// the extracted transactions match what the speaker actually said.
import type { ExtractedItem, TxType } from "./extract.ts";

export interface ExpectedItem {
  type: TxType;
  amount_millimes: number | null;
  category: string;
  date_offset: number;
}

export interface ItemScore {
  count_ok: boolean; // same number of items as expected
  fields: number; // expected items * 4
  amount: number; // matching amounts (null == null counts as a match)
  type: number;
  category: number;
  date: number;
  all_ok: boolean; // every field of every item right, and nothing extra
}

export function normalize(text: string): string {
  return text
    .toLowerCase()
    .normalize("NFKD")
    .replace(/[ً-ٰٟ̀-ͯ]/g, "") // Arabic harakat and Latin accents
    .replace(/[أإآ]/g, "ا") // alef variants -> alef
    .replace(/[^\p{L}\p{N}\s]/gu, " ")
    .replace(/\s+/g, " ")
    .trim();
}

/** Word error rate: word-level edit distance / reference length. */
export function wer(reference: string, hypothesis: string): number {
  const r = normalize(reference).split(" ").filter(Boolean);
  const h = normalize(hypothesis).split(" ").filter(Boolean);
  if (r.length === 0) return h.length ? 1 : 0;
  let prev = Array.from({ length: h.length + 1 }, (_, j) => j);
  for (let i = 1; i <= r.length; i++) {
    const cur = [i];
    for (let j = 1; j <= h.length; j++) {
      cur[j] = Math.min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + (r[i - 1] === h[j - 1] ? 0 : 1));
    }
    prev = cur;
  }
  return prev[h.length] / r.length;
}

export function addDays(isoDate: string, days: number): string {
  const d = new Date(`${isoDate}T12:00:00Z`);
  d.setUTCDate(d.getUTCDate() + days);
  return d.toISOString().slice(0, 10);
}

export function scoreItems(expected: ExpectedItem[], got: ExtractedItem[], today: string): ItemScore {
  const remaining = [...got];
  const s: ItemScore = {
    count_ok: expected.length === got.length,
    fields: expected.length * 4,
    amount: 0,
    type: 0,
    category: 0,
    date: 0,
    all_ok: false,
  };
  for (const e of expected) {
    const wantDate = addDays(today, e.date_offset);
    const matches = (g: ExtractedItem) =>
      [g.amount_millimes === e.amount_millimes, g.type === e.type, g.category === e.category, g.date === wantDate];
    // pair each expected item with the extracted item that matches it best
    let best = -1;
    let bestHits = -1;
    remaining.forEach((g, i) => {
      const hits = matches(g).filter(Boolean).length;
      if (hits > bestHits) [best, bestHits] = [i, hits];
    });
    if (best < 0) continue;
    const [amount, type, category, date] = matches(remaining[best]);
    remaining.splice(best, 1);
    s.amount += +amount;
    s.type += +type;
    s.category += +category;
    s.date += +date;
  }
  s.all_ok = s.count_ok && s.amount + s.type + s.category + s.date === s.fields;
  return s;
}
