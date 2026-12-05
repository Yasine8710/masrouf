// deno test supabase/functions
import { assertEquals, assertRejects, assertThrows } from "jsr:@std/assert@1";
import { HttpError } from "../_shared/http.ts";
import { readWav, transcribe } from "../_shared/stt.ts";
import { type CategoryRow, categoryOptions, notices, parseVoiceForm, toDrafts } from "./lib.ts";

function wav(seconds: number, sampleRate = 16000, channels = 1): Uint8Array<ArrayBuffer> {
  const bytesPerSample = 2;
  const n = Math.round(seconds * sampleRate) * channels * bytesPerSample;
  const b = new Uint8Array(44 + n);
  const v = new DataView(b.buffer);
  const w = (o: number, s: string) => [...s].forEach((c, i) => (b[o + i] = c.charCodeAt(0)));
  w(0, "RIFF"); v.setUint32(4, 36 + n, true); w(8, "WAVE");
  w(12, "fmt "); v.setUint32(16, 16, true); v.setUint16(20, 1, true); v.setUint16(22, channels, true);
  v.setUint32(24, sampleRate, true); v.setUint32(28, sampleRate * channels * bytesPerSample, true);
  v.setUint16(32, channels * bytesPerSample, true); v.setUint16(34, 16, true);
  w(36, "data"); v.setUint32(40, n, true);
  return b;
}

const form = (fields: Record<string, string | Uint8Array<ArrayBuffer>>) => {
  const f = new FormData();
  for (const [k, v] of Object.entries(fields)) f.append(k, typeof v === "string" ? v : new File([v], "a.wav"));
  return f;
};

Deno.test("reads WAV headers", () => {
  const info = readWav(wav(2));
  assertEquals([info.sampleRate, info.channels, info.bitsPerSample, info.seconds], [16000, 1, 16, 2]);
  assertThrows(() => readWav(new TextEncoder().encode("definitely not a wav file, just some text....")), HttpError);
});

Deno.test("accepts a valid recording or a text", async () => {
  assertEquals((await parseVoiceForm(form({ audio: wav(3), today: "2026-12-04" }))).input.kind, "audio");
  const t = await parseVoiceForm(form({ text: "  khlast 12 dinar 9ahwa " }));
  assertEquals(t.input, { kind: "text", text: "khlast 12 dinar 9ahwa" });
});

Deno.test("rejects bad recordings", async () => {
  for (const [f, code] of [
    [form({}), "bad_request"],
    [form({ audio: wav(2, 44100) }), "bad_audio"],
    [form({ audio: wav(2, 16000, 2) }), "bad_audio"],
    [form({ audio: wav(0.1) }), "audio_too_short"],
    [form({ audio: wav(31) }), "audio_too_long"],
    [form({ text: "x".repeat(301) }), "text_too_long"],
  ] as const) {
    const e = await assertRejects(() => parseVoiceForm(f), HttpError);
    assertEquals(e.code, code);
  }
});

const rows: CategoryRow[] = [
  { id: "id-coffee", default_key: "coffee", kind: "expense", label: "قهوة", default_name_en: "Coffee" },
  { id: "id-chicha", default_key: null, kind: "expense", label: "Chicha", default_name_en: null },
  { id: "id-salary", default_key: "salary", kind: "income", label: "Salary", default_name_en: "Salary" },
];

Deno.test("maps categories to readable keys and back", () => {
  const { options, byKey } = categoryOptions(rows);
  assertEquals(options.map((o) => o.key), ["coffee", "custom_1", "salary"]);
  assertEquals(options[0].label, "قهوة (Coffee)");
  assertEquals(options[2].label, "Salary");
  assertEquals(byKey.get("custom_1")?.id, "id-chicha");
});

Deno.test("builds drafts: multiple items, missing amount, wrong-kind category dropped", () => {
  const { byKey } = categoryOptions(rows);
  const drafts = toDrafts([
    { type: "expense", amount_millimes: 1800, category: "coffee", date: "2026-12-04", note: "9ahwa" },
    { type: "expense", amount_millimes: null, category: "custom_1", date: "2026-12-03", note: "chicha" },
    { type: "expense", amount_millimes: 5000, category: "salary", date: "2026-12-04", note: "?" },
  ], byKey);
  assertEquals(drafts[0], {
    type: "expense", amount_millimes: 1800, category_id: "id-coffee", category_label: "قهوة",
    occurred_on: "2026-12-04", note: "9ahwa", needs_amount: false,
  });
  assertEquals(drafts[1].needs_amount, true);
  assertEquals(drafts[2].category_id, null);
  assertEquals(notices("x", drafts), ["missing_amount", "several_items"]);
  assertEquals(notices("", []), ["nothing_heard"]);
  assertEquals(notices("bla bla", []), ["not_understood"]);
});

Deno.test("STT providers send the right request and read the transcript", async () => {
  const realFetch = globalThis.fetch;
  const calls: { url: string; init?: RequestInit }[] = [];
  const replies: Record<string, unknown> = {
    "speech.googleapis.com": { results: [{ alternatives: [{ transcript: "خلصت 12 دينار" }] }, { alternatives: [{ transcript: "9ahwa" }] }] },
    "stt.speech.microsoft.com": { RecognitionStatus: "Success", DisplayText: "خلصت 12 دينار قهوة" },
    "api.openai.com": { text: "khlast 12 dinar 9ahwa" },
  };
  globalThis.fetch = ((url: string, init?: RequestInit) => {
    calls.push({ url: String(url), init });
    const host = Object.keys(replies).find((h) => String(url).includes(h))!;
    return Promise.resolve(new Response(JSON.stringify(replies[host]), { status: 200 }));
  }) as typeof fetch;
  try {
    Deno.env.set("GOOGLE_STT_API_KEY", "g");
    Deno.env.set("AZURE_SPEECH_KEY", "a");
    Deno.env.set("AZURE_SPEECH_REGION", "westeurope");
    Deno.env.set("OPENAI_API_KEY", "o");
    assertEquals(await transcribe(wav(1), "google"), "خلصت 12 دينار 9ahwa");
    assertEquals(JSON.parse(calls[0].init!.body as string).config.languageCode, "ar-TN");
    assertEquals(await transcribe(wav(1), "azure"), "خلصت 12 دينار قهوة");
    assertEquals(calls[1].url.startsWith("https://westeurope.stt.speech.microsoft.com/"), true);
    assertEquals(await transcribe(wav(1), "openai"), "khlast 12 dinar 9ahwa");
    assertEquals((calls[2].init!.body as FormData).get("model"), "gpt-4o-transcribe");

    globalThis.fetch = (() => Promise.resolve(new Response("boom", { status: 500 }))) as typeof fetch;
    const e = await assertRejects(() => transcribe(wav(1), "openai"), HttpError);
    assertEquals(e.code, "stt_unavailable");
  } finally {
    globalThis.fetch = realFetch;
  }
});
