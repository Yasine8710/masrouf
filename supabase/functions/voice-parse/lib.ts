// Pure logic of voice entry (no network), kept separate so it can be unit-tested.
import type { CategoryOption, ExtractedItem } from "../_shared/extract.ts";
import { HttpError } from "../_shared/http.ts";
import { readWav } from "../_shared/stt.ts";

export const AUDIO_LIMITS = { maxBytes: 2_000_000, minSeconds: 0.3, maxSeconds: 30 };
export const TEXT_MAX_CHARS = 300;

/** A row of the category_labels view. */
export interface CategoryRow {
  id: string;
  default_key: string | null;
  kind: "income" | "expense";
  label: string;
  default_name_en: string | null;
}

/** What the confirm card shows. Nothing is saved until the user confirms in the app. */
export interface Draft {
  type: "income" | "expense";
  amount_millimes: number | null;
  category_id: string | null;
  category_label: string | null;
  occurred_on: string;
  note: string;
  needs_amount: boolean; // no amount was heard: the card asks for it
}

/** Notice codes the app turns into a localized message. */
export type Notice = "nothing_heard" | "not_understood" | "missing_amount" | "several_items";

export type VoiceInput = { kind: "audio"; wav: Uint8Array<ArrayBuffer> } | { kind: "text"; text: string };

/** Reads the multipart form: either `audio` (16 kHz mono WAV) or `text` (to re-parse an edited transcript). */
export async function parseVoiceForm(form: FormData): Promise<{ input: VoiceInput; today: unknown }> {
  const today = form.get("today") ?? undefined;
  const audio = form.get("audio");
  const text = form.get("text");
  if (audio instanceof File) {
    if (audio.size > AUDIO_LIMITS.maxBytes) {
      throw new HttpError(413, "audio_too_long", `Recordings are limited to ${AUDIO_LIMITS.maxSeconds} seconds.`);
    }
    const wav = new Uint8Array(await audio.arrayBuffer());
    const info = readWav(wav);
    if (info.sampleRate !== 16000 || info.channels !== 1 || info.bitsPerSample !== 16) {
      throw new HttpError(400, "bad_audio", "Audio must be a 16 kHz mono WAV recording.");
    }
    if (info.seconds > AUDIO_LIMITS.maxSeconds) {
      throw new HttpError(413, "audio_too_long", `Recordings are limited to ${AUDIO_LIMITS.maxSeconds} seconds.`);
    }
    if (info.seconds < AUDIO_LIMITS.minSeconds) {
      throw new HttpError(400, "audio_too_short", "The recording is too short. Hold the button while you speak.");
    }
    return { input: { kind: "audio", wav }, today };
  }
  if (typeof text === "string" && text.trim()) {
    if (text.length > TEXT_MAX_CHARS) throw new HttpError(400, "text_too_long", `Text is limited to ${TEXT_MAX_CHARS} characters.`);
    return { input: { kind: "text", text: text.trim() }, today };
  }
  throw new HttpError(400, "bad_request", "Send an audio recording or a text.");
}

/**
 * The user's visible categories as options for the model. Defaults keep their
 * readable key ("coffee"); custom ones get "custom_1", "custom_2"... Keys map back to ids.
 */
export function categoryOptions(rows: CategoryRow[]): { options: CategoryOption[]; byKey: Map<string, CategoryRow> } {
  const byKey = new Map<string, CategoryRow>();
  const options: CategoryOption[] = [];
  let custom = 0;
  for (const row of rows) {
    const key = row.default_key ?? `custom_${++custom}`;
    byKey.set(key, row);
    const english = row.default_name_en && row.default_name_en !== row.label ? ` (${row.default_name_en})` : "";
    options.push({ key, kind: row.kind, label: `${row.label}${english}` });
  }
  return { options, byKey };
}

export function toDrafts(items: ExtractedItem[], byKey: Map<string, CategoryRow>): Draft[] {
  return items.map((item) => {
    const row = byKey.get(item.category);
    // Ignore a category of the wrong kind rather than fail the save later.
    const category = row && row.kind === item.type ? row : undefined;
    return {
      type: item.type,
      amount_millimes: item.amount_millimes,
      category_id: category?.id ?? null,
      category_label: category?.label ?? null,
      occurred_on: item.date,
      note: item.note,
      needs_amount: item.amount_millimes === null,
    };
  });
}

export function notices(transcript: string, drafts: Draft[]): Notice[] {
  if (!transcript.trim()) return ["nothing_heard"];
  if (!drafts.length) return ["not_understood"];
  const out: Notice[] = [];
  if (drafts.some((d) => d.needs_amount)) out.push("missing_amount");
  if (drafts.length > 1) out.push("several_items");
  return out;
}
