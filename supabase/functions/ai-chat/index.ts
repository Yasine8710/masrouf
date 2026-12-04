// AI assistant chat grounded on the user's own data (issue #13).
//
// POST /functions/v1/ai-chat
//   Authorization: Bearer <user access token>
//   { "messages": [{ "role": "user", "content": "9adech sraft 3al 9ahwa had echhar?" }], "today": "2026-12-04" }
// -> 200 { "reply": "..." }
//    401 unauthorized | 400 bad_request | 429 rate_limited | 502/503 ai_unavailable/ai_busy
//
// The app keeps the conversation and sends it each time (last 20 messages).
// Only a summary of the user's data goes to the LLM (see ai_financial_summary
// in supabase/migrations), never raw tables, names or emails.
import { anthropic, claudeError, MODEL } from "../_shared/anthropic.ts";
import { clientToday, json, serve } from "../_shared/http.ts";
import { consumeQuota, recordUsage, userFromRequest } from "../_shared/supabase.ts";
import { dataBlock, parseChatRequest, REFUSAL_REPLY, SYSTEM_PROMPT } from "./lib.ts";

const EFFORT = (Deno.env.get("AI_CHAT_EFFORT") ?? "low") as "low" | "medium" | "high";

serve(async (req) => {
  const { supabase } = await userFromRequest(req);
  const { messages, today: rawToday } = parseChatRequest(await req.json().catch(() => null));
  const usageId = await consumeQuota(supabase, "chat");

  const { data: summary, error } = await supabase.rpc("ai_financial_summary", { p_today: clientToday(rawToday) });
  if (error) throw error;

  let response;
  try {
    response = await anthropic().beta.messages.create({
      model: MODEL,
      max_tokens: 8000,
      // If a safety classifier declines, retry on Anthropic's recommended fallback model.
      betas: ["server-side-fallback-2026-07-01"],
      fallbacks: "default",
      output_config: { effort: EFFORT },
      // Caches the conversation prefix, so follow-up questions are cheaper.
      cache_control: { type: "ephemeral" },
      system: [
        { type: "text", text: SYSTEM_PROMPT },
        { type: "text", text: dataBlock(summary) },
      ],
      messages,
    });
  } catch (e) {
    claudeError(e);
  }

  await recordUsage(supabase, usageId, response.model, response.usage);

  if (response.stop_reason === "refusal") return json({ reply: REFUSAL_REPLY });
  const reply = response.content
    .flatMap((block) => (block.type === "text" ? [block.text] : []))
    .join("")
    .trim();
  return json({ reply: reply || REFUSAL_REPLY });
});
