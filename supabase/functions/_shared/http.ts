// Small HTTP helpers shared by the Edge Functions.

export const corsHeaders: Record<string, string> = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

/** An error whose message is safe to show to the user. */
export class HttpError extends Error {
  status: number;
  code: string;
  constructor(status: number, code: string, message: string) {
    super(message);
    this.status = status;
    this.code = code;
  }
}

export function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "content-type": "application/json; charset=utf-8" },
  });
}

/** Wraps a POST handler: CORS preflight, method check, and errors as JSON `{error, message}`. */
export function serve(handler: (req: Request) => Promise<Response>) {
  Deno.serve(async (req) => {
    if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
    if (req.method !== "POST") return json({ error: "method_not_allowed", message: "Use POST." }, 405);
    try {
      return await handler(req);
    } catch (e) {
      if (e instanceof HttpError) return json({ error: e.code, message: e.message }, e.status);
      console.error(e);
      return json({ error: "internal", message: "Something went wrong. Try again." }, 500);
    }
  });
}

const ISO_DATE = /^\d{4}-\d{2}-\d{2}$/;

/**
 * The user's local date as sent by the app (Tunisia is UTC+1), falling back to
 * the server's date when missing or more than two days off.
 */
export function clientToday(value: unknown, now = new Date()): string {
  const server = now.toISOString().slice(0, 10);
  if (typeof value !== "string" || !ISO_DATE.test(value)) return server;
  const diffDays = Math.abs(Date.parse(`${value}T00:00:00Z`) - Date.parse(`${server}T00:00:00Z`)) / 86_400_000;
  return Number.isFinite(diffDays) && diffDays <= 2 ? value : server;
}
