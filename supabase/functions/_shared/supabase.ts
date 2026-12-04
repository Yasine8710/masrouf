// Supabase access from Edge Functions, always as the calling user so that row
// level security applies. The service-role key is never used here.
import { createClient, type SupabaseClient } from "@supabase/supabase-js";
import { HttpError } from "./http.ts";

export interface UserContext {
  supabase: SupabaseClient;
  userId: string;
}

export async function userFromRequest(req: Request): Promise<UserContext> {
  const authorization = req.headers.get("Authorization") ?? "";
  if (!authorization.startsWith("Bearer ")) {
    throw new HttpError(401, "unauthorized", "Please log in again.");
  }
  const supabase = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_ANON_KEY")!, {
    global: { headers: { Authorization: authorization } },
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const { data, error } = await supabase.auth.getUser(authorization.slice("Bearer ".length));
  if (error || !data.user) throw new HttpError(401, "unauthorized", "Please log in again.");
  return { supabase, userId: data.user.id };
}

/** Takes one request from the user's quota for `feature`, or throws 429. Returns the usage row id. */
export async function consumeQuota(supabase: SupabaseClient, feature: "chat" | "voice"): Promise<number> {
  const { data, error } = await supabase.rpc("consume_ai_quota", { p_feature: feature });
  if (error) throw error;
  if (data === null) {
    throw new HttpError(429, "rate_limited", "You've reached the limit for now. Try again a bit later.");
  }
  return data as number;
}

export async function recordUsage(
  supabase: SupabaseClient,
  usageId: number,
  model: string,
  usage: { input_tokens: number; output_tokens: number },
): Promise<void> {
  const { error } = await supabase.rpc("record_ai_usage", {
    p_id: usageId,
    p_model: model,
    p_input_tokens: usage.input_tokens,
    p_output_tokens: usage.output_tokens,
  });
  if (error) console.error("record_ai_usage failed", error);
}
