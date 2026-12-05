// Voice entry: speak a transaction (issue #12).
//
// POST /functions/v1/voice-parse            (multipart/form-data)
//   Authorization: Bearer <user access token>
//   audio: 16 kHz mono 16-bit WAV, max 30 s     -- or --   text: "khlast 12 dinar 9ahwa"
//   today: "2026-12-04"                          (the phone's local date)
// -> 200 { "transcript": "...", "drafts": [Draft, ...], "notices": ["missing_amount", ...] }
//    400 bad_audio | audio_too_short | bad_request, 401, 413 audio_too_long, 429 rate_limited,
//    502 stt_unavailable | ai_unavailable, 503 ai_busy
//
// This function never saves anything. The app shows the drafts on a confirm
// card; the user edits or saves, and only then does the app insert the
// transaction (source = 'voice'). Send `text` to re-parse an edited transcript.
import Anthropic from "@anthropic-ai/sdk";
import { anthropic, claudeError, MODEL } from "../_shared/anthropic.ts";
import { extractTransactions } from "../_shared/extract.ts";
import { clientToday, HttpError, json, serve } from "../_shared/http.ts";
import { transcribe } from "../_shared/stt.ts";
import { consumeQuota, recordUsage, userFromRequest } from "../_shared/supabase.ts";
import { type CategoryRow, categoryOptions, notices, parseVoiceForm, toDrafts } from "./lib.ts";

serve(async (req) => {
  const { supabase } = await userFromRequest(req);
  const form = await req.formData().catch(() => {
    throw new HttpError(400, "bad_request", "Send multipart/form-data with an audio file or a text field.");
  });
  const { input, today: rawToday } = await parseVoiceForm(form);
  const today = clientToday(rawToday);
  const usageId = await consumeQuota(supabase, "voice");

  const transcript = input.kind === "audio" ? await transcribe(input.wav) : input.text;
  if (!transcript) return json({ transcript: "", drafts: [], notices: notices("", []) });

  const { data: rows, error } = await supabase
    .from("category_labels")
    .select("id, default_key, kind, label, default_name_en")
    .eq("hidden", false)
    .order("sort_order");
  if (error) throw error;
  const { options, byKey } = categoryOptions(rows as CategoryRow[]);

  let result;
  try {
    result = await extractTransactions(anthropic(), { transcript, today, categories: options, model: MODEL });
  } catch (e) {
    if (e instanceof Anthropic.APIError || e instanceof Anthropic.APIConnectionError) claudeError(e);
    throw e;
  }
  await recordUsage(supabase, usageId, result.model, result.usage);

  const drafts = toDrafts(result.items, byKey);
  return json({ transcript, drafts, notices: notices(transcript, drafts) });
});
