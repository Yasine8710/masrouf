// Delete account (issue #16): permanently deletes the signed-in user and all of
// their data. Required by both app stores.
//
// POST /functions/v1/delete-account
//   Authorization: Bearer <user access token>
//   { "confirm": "DELETE" }
// -> 200 { "deleted": true }        the app then signs out locally
//    400 confirmation_required | 401 unauthorized
//
// Deleting the auth user cascades to every table (profiles, categories,
// transactions, budgets, recurring, ai_usage): every user_id references
// auth.users ON DELETE CASCADE, and supabase/tests/database/005_security.test.sql
// fails if a new table forgets to. Files in Storage don't cascade: when receipt
// scans (#17) add a bucket, delete the user's folder here first.
import { createClient } from "@supabase/supabase-js";
import { HttpError, json, serve } from "../_shared/http.ts";
import { userFromRequest } from "../_shared/supabase.ts";

serve(async (req) => {
  const { userId } = await userFromRequest(req);
  const body = await req.json().catch(() => null) as { confirm?: unknown } | null;
  if (body?.confirm !== "DELETE") {
    throw new HttpError(400, "confirmation_required", 'Send { "confirm": "DELETE" } to delete the account.');
  }

  // The only place the service-role key is used: deleting an auth user needs the admin API.
  const admin = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const { error } = await admin.auth.admin.deleteUser(userId); // hard delete, revokes sessions
  if (error) {
    console.error("deleteUser failed", error);
    throw new HttpError(500, "delete_failed", "We couldn't delete your account. Try again or contact us.");
  }
  console.log(`account deleted: ${userId}`);
  return json({ deleted: true });
});
