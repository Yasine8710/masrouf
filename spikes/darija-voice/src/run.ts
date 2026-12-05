// Darija voice spike runner (issue #11).
//
//   node src/run.ts stt     [--providers google,azure,openai]   transcribe recordings/<speaker>/<id>.wav
//   node src/run.ts extract [--source reference|google|azure|openai|all] [--model claude-opus-5-5] [--dry-run]
//   node src/run.ts report                                      write results/report.md
//
// Results are appended to results/*.jsonl and already-done work is skipped, so
// a run can be stopped and resumed. Delete results/ to start over.
import Anthropic from "@anthropic-ai/sdk";
import { appendFileSync, existsSync, mkdirSync, readdirSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { type CategoryOption, DEFAULT_MODEL, type ExtractedItem, extractTransactions } from "./extract.ts";
import { addDays, type ExpectedItem, scoreItems, wer } from "./score.ts";
import { availableProviders, wavDurationSeconds } from "./stt.ts";

const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..");
const RESULTS = join(ROOT, "results");
const RECORDINGS = join(ROOT, "recordings");
const TRANSCRIPTS = join(RESULTS, "transcripts.jsonl");
const EXTRACTIONS = join(RESULTS, "extractions.jsonl");

if (existsSync(join(ROOT, ".env"))) process.loadEnvFile(join(ROOT, ".env"));

interface Phrase { id: string; lang: string; say: string; expect: ExpectedItem[] }
interface Transcript { speaker: string; id: string; provider: string; text: string; ms: number; duration_s: number; error?: string }
interface Extraction {
  speaker: string; id: string; source: string; model: string; today: string; transcript: string;
  items: ExtractedItem[]; refused: boolean; ms: number; usage: { input_tokens: number; output_tokens: number }; error?: string;
}

// Mirrors public.default_categories (supabase/migrations, issue #3).
const CATEGORIES: CategoryOption[] = [
  ["food", "expense", "Food, groceries, snacks (ماكلة)"], ["coffee", "expense", "Coffee, café (قهوة)"],
  ["transport", "expense", "Bus, metro, train (نقل)"], ["louage_taxi", "expense", "Louage and taxi"],
  ["fuel", "expense", "Fuel, essence (بنزين)"], ["rent", "expense", "Rent (كراء)"],
  ["bills", "expense", "Bills: STEG electricity/gas, SONEDE water"], ["phone_recharge", "expense", "Phone top-up (recharge)"],
  ["internet", "expense", "Internet subscription"], ["family", "expense", "Money given to family (العايلة)"],
  ["going_out", "expense", "Going out, restaurants, cinema (خرجات)"], ["health", "expense", "Health, pharmacy, doctor"],
  ["education", "expense", "Education, books, courses (قراية)"], ["clothes", "expense", "Clothes, shoes (حوايج)"],
  ["occasions", "expense", "Weddings, Eid, gifts, celebrations"], ["other_expense", "expense", "Other expenses"],
  ["salary", "income", "Salary (شهرية)"], ["freelance", "income", "Freelance, side jobs, paid work"],
  ["family_support", "income", "Money from family, pocket money (masrouf)"], ["other_income", "income", "Other income"],
].map(([key, kind, label]) => ({ key, kind: kind as CategoryOption["kind"], label }));

const phrases: Phrase[] = JSON.parse(readFileSync(join(ROOT, "phrases.json"), "utf8")).phrases;
const byId = new Map(phrases.map((p) => [p.id, p]));

function arg(name: string): string | undefined {
  const i = process.argv.indexOf(`--${name}`);
  return i > 0 ? process.argv[i + 1] : undefined;
}

function readJsonl<T>(file: string): T[] {
  if (!existsSync(file)) return [];
  return readFileSync(file, "utf8").split("\n").filter(Boolean).map((l) => JSON.parse(l) as T);
}

function append(file: string, record: unknown) {
  mkdirSync(RESULTS, { recursive: true });
  appendFileSync(file, JSON.stringify(record) + "\n");
}

function today(): string {
  return new Date().toISOString().slice(0, 10);
}

function recordings(): { speaker: string; id: string; path: string }[] {
  if (!existsSync(RECORDINGS)) return [];
  return readdirSync(RECORDINGS, { withFileTypes: true }).filter((d) => d.isDirectory()).flatMap((d) =>
    readdirSync(join(RECORDINGS, d.name)).filter((f) => f.endsWith(".wav") && byId.has(f.slice(0, -4)))
      .map((f) => ({ speaker: d.name, id: f.slice(0, -4), path: join(RECORDINGS, d.name, f) }))
  );
}

async function runStt() {
  const providers = availableProviders(arg("providers")?.split(","));
  if (!providers.length) throw new Error("No STT provider configured. Set the keys listed in README.md in .env.");
  const files = recordings();
  if (!files.length) throw new Error(`No recordings found in ${RECORDINGS}/<speaker>/<id>.wav`);
  const done = new Set(readJsonl<Transcript>(TRANSCRIPTS).filter((t) => !t.error).map((t) => `${t.speaker}/${t.id}/${t.provider}`));
  for (const f of files) {
    const wav = new Uint8Array(readFileSync(f.path));
    const duration_s = wavDurationSeconds(wav);
    for (const p of providers) {
      if (done.has(`${f.speaker}/${f.id}/${p.name}`)) continue;
      const t0 = performance.now();
      try {
        const text = await p.transcribe(wav);
        const ms = Math.round(performance.now() - t0);
        append(TRANSCRIPTS, { speaker: f.speaker, id: f.id, provider: p.name, text, ms, duration_s } satisfies Transcript);
        console.log(`${p.name.padEnd(7)} ${f.speaker}/${f.id}  ${text}`);
      } catch (e) {
        append(TRANSCRIPTS, { speaker: f.speaker, id: f.id, provider: p.name, text: "", ms: 0, duration_s, error: String(e) });
        console.error(`${p.name} ${f.speaker}/${f.id} failed: ${e}`);
      }
    }
  }
}

async function runExtract() {
  const source = arg("source") ?? "reference";
  const model = arg("model") ?? DEFAULT_MODEL;
  const dryRun = process.argv.includes("--dry-run");
  const day = today();

  // "reference" = the written phrase, i.e. a perfect transcript: measures the LLM on its own.
  const inputs = source === "reference"
    ? phrases.map((p) => ({ speaker: "(text)", id: p.id, source, text: p.say }))
    : readJsonl<Transcript>(TRANSCRIPTS).filter((t) => !t.error && (source === "all" || t.provider === source))
      .map((t) => ({ speaker: t.speaker, id: t.id, source: t.provider, text: t.text }));
  if (!inputs.length) throw new Error(`Nothing to extract for --source ${source}. Run "stt" first.`);

  const done = new Set(readJsonl<Extraction>(EXTRACTIONS).filter((x) => !x.error)
    .map((x) => `${x.speaker}/${x.id}/${x.source}/${x.model}`));
  const client = dryRun ? null : new Anthropic();
  const modelName = dryRun ? "dry-run" : model;

  for (const input of inputs) {
    if (done.has(`${input.speaker}/${input.id}/${input.source}/${modelName}`)) continue;
    const base = { speaker: input.speaker, id: input.id, source: input.source, model: modelName, today: day, transcript: input.text };
    const t0 = performance.now();
    try {
      const result = client
        ? await extractTransactions(client, { transcript: input.text, today: day, categories: CATEGORIES, model })
        : { // pretend the model was perfect: checks the pipeline and scoring without an API key
          items: byId.get(input.id)!.expect.map((e) => ({ ...e, date: addDays(day, e.date_offset), note: "" })),
          refused: false, usage: { input_tokens: 0, output_tokens: 0 },
        };
      const ms = Math.round(performance.now() - t0);
      append(EXTRACTIONS, { ...base, items: result.items, refused: result.refused, ms, usage: result.usage } satisfies Extraction);
      console.log(`${input.source.padEnd(9)} ${input.speaker}/${input.id}  ${JSON.stringify(result.items)}`);
    } catch (e) {
      append(EXTRACTIONS, { ...base, items: [], refused: false, ms: 0, usage: { input_tokens: 0, output_tokens: 0 }, error: String(e) });
      console.error(`${input.speaker}/${input.id} failed: ${e}`);
    }
  }
}

const pct = (n: number, d: number) => (d ? `${((100 * n) / d).toFixed(0)}%` : "-");
const avg = (xs: number[]) => (xs.length ? xs.reduce((a, b) => a + b, 0) / xs.length : 0);

function runReport() {
  const prices = JSON.parse(readFileSync(join(ROOT, "prices.json"), "utf8"));
  const transcripts = readJsonl<Transcript>(TRANSCRIPTS).filter((t) => !t.error);
  const tKey = (t: { speaker: string; id: string; source?: string; provider?: string }) => `${t.speaker}/${t.id}/${t.provider ?? t.source}`;
  const tByKey = new Map(transcripts.map((t) => [tKey(t), t]));
  const extractions = readJsonl<Extraction>(EXTRACTIONS).filter((x) => !x.error);

  const groups = new Map<string, Extraction[]>();
  for (const x of extractions) {
    const k = `${x.source} + ${x.model}`;
    groups.set(k, [...(groups.get(k) ?? []), x]);
  }

  const rows: string[] = [];
  const failures: string[] = [];
  for (const [k, xs] of [...groups].sort()) {
    let fields = 0, amount = 0, type = 0, category = 0, date = 0, allOk = 0, multiOk = 0, multiN = 0, noAmtOk = 0, noAmtN = 0;
    const wers: number[] = [], sttMs: number[] = [], llmMs: number[] = [], costs: number[] = [];
    for (const x of xs) {
      const phrase = byId.get(x.id)!;
      const s = scoreItems(phrase.expect, x.items, x.today);
      fields += s.fields; amount += s.amount; type += s.type; category += s.category; date += s.date;
      if (s.all_ok) allOk++;
      else failures.push(`| ${k} | ${x.speaker}/${x.id} | ${phrase.say} | ${x.transcript} | ${x.items.map((i) => `${i.type} ${i.amount_millimes ?? "?"} ${i.category} ${i.date}`).join("; ") || "(none)"} |`);
      if (phrase.expect.length > 1) { multiN++; if (s.count_ok) multiOk++; }
      if (phrase.expect.some((e) => e.amount_millimes === null)) { noAmtN++; if (s.amount === s.fields / 4) noAmtOk++; }
      llmMs.push(x.ms);
      const llm = prices.llm_per_mtok_usd[x.model];
      let cost = llm ? (x.usage.input_tokens * llm.input + x.usage.output_tokens * llm.output) / 1e6 : 0;
      const t = tByKey.get(tKey(x));
      if (t) {
        wers.push(wer(phrase.say, t.text));
        sttMs.push(t.ms);
        cost += ((prices.stt_per_minute_usd[t.provider] ?? 0) * t.duration_s) / 60;
      }
      costs.push(cost);
    }
    const n = fields / 4;
    rows.push(`| ${k} | ${xs.length} | ${wers.length ? avg(wers).toFixed(2) : "-"} | ${pct(amount, n)} | ${pct(type, n)} | ${pct(category, n)} | ${pct(date, n)} | ${pct(multiOk, multiN)} | ${pct(noAmtOk, noAmtN)} | **${pct(allOk, xs.length)}** | ${sttMs.length ? Math.round(avg(sttMs)) : "-"} | ${Math.round(avg(llmMs))} | ${avg(costs) ? "$" + avg(costs).toFixed(4) : "-"} |`);
  }

  const md = `# Darija voice spike: results

Generated ${new Date().toISOString()} by \`node src/run.ts report\`.

| Source + model | Entries | WER | Amount | Type | Category | Date | Multi-item | No amount | **All correct** | STT ms | LLM ms | Cost / entry |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
${rows.join("\n")}

- **Source** "reference" is the written phrase (a perfect transcript), so it measures the LLM alone. Other sources are speech-to-text providers on the real recordings.
- **WER** is the word error rate against the written phrase. Darija has no fixed spelling, so a high WER doesn't always mean a wrong transaction; the field accuracies are what matter.
- **All correct** means every field of every item matched and nothing extra was returned.
- **Cost / entry** uses prices.json (check it is current): STT per minute of audio + LLM tokens (thinking tokens are billed as output).

## Misses

| Source + model | Recording | Said | Transcript | Extracted |
|---|---|---|---|---|
${failures.join("\n")}
`;
  mkdirSync(RESULTS, { recursive: true });
  writeFileSync(join(RESULTS, "report.md"), md);
  console.log(md);
}

const command = process.argv[2];
const commands: Record<string, () => unknown> = { stt: runStt, extract: runExtract, report: runReport };
if (!commands[command]) {
  console.log("usage: node src/run.ts <stt|extract|report> [options]   (see README.md)");
  process.exit(1);
}
await commands[command]();
