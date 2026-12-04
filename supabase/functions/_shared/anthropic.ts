// Claude client for the Edge Functions. The API key is a Supabase secret
// (ANTHROPIC_API_KEY); it never leaves the server.
import Anthropic from "@anthropic-ai/sdk";
import { HttpError } from "./http.ts";

export const MODEL = Deno.env.get("ANTHROPIC_MODEL") ?? "claude-opus-5-5";

let client: Anthropic | undefined;

export function anthropic(): Anthropic {
  client ??= new Anthropic({ maxRetries: 2, timeout: 60_000 });
  return client;
}

/** Maps Claude API failures to messages the app can show. */
export function claudeError(e: unknown): never {
  if (e instanceof Anthropic.RateLimitError || (e instanceof Anthropic.APIError && e.status === 529)) {
    throw new HttpError(503, "ai_busy", "The assistant is busy right now. Try again in a minute.");
  }
  if (e instanceof Anthropic.APIConnectionError || e instanceof Anthropic.APIError) {
    console.error("Claude API error", e);
    throw new HttpError(502, "ai_unavailable", "The assistant is unavailable right now. Try again later.");
  }
  throw e;
}
