import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function jsonResponse(body: Record<string, string>, status: number) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

Deno.serve(async (request: Request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (request.method !== "POST") {
    return jsonResponse({ error: "Method not allowed" }, 405);
  }

  const authorization = request.headers.get("Authorization");
  const token = authorization?.match(/^Bearer\s+(.+)$/i)?.[1];
  if (!token) {
    return jsonResponse({ error: "Authentication required" }, 401);
  }

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
    if (!supabaseUrl || !anonKey || !serviceRoleKey) {
      console.error("Required Supabase environment variables are missing");
      return jsonResponse({ error: "Server is not configured" }, 500);
    }

    const authClient = createClient(supabaseUrl, anonKey);
    const { data: { user }, error: authError } = await authClient.auth.getUser(token);
    if (authError || !user) {
      return jsonResponse({ error: "Invalid authentication" }, 401);
    }

    const adminClient = createClient(supabaseUrl, serviceRoleKey, {
      auth: { autoRefreshToken: false, persistSession: false },
    });
    const { data: profile, error: profileError } = await adminClient
      .from("profiles")
      .select("role")
      .eq("id", user.id)
      .maybeSingle();
    if (profileError) {
      console.error("Could not verify the caller's admin role", profileError);
      return jsonResponse({ error: "Could not verify admin access" }, 500);
    }
    if (profile?.role !== "admin") {
      return jsonResponse({ error: "Admin access required" }, 403);
    }

    let body: unknown;
    try {
      body = await request.json();
    } catch {
      return jsonResponse({ error: "Invalid request body" }, 400);
    }
    if (
      typeof body !== "object" ||
      body === null ||
      !("userId" in body) ||
      !("password" in body)
    ) {
      return jsonResponse({ error: "User ID and password are required" }, 400);
    }

    const { userId, password } = body as {
      userId: unknown;
      password: unknown;
    };
    if (
      typeof userId !== "string" ||
      !/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i
        .test(userId) ||
      typeof password !== "string" ||
      password.length < 8 ||
      password.length > 128
    ) {
      return jsonResponse(
        { error: "Provide a valid user ID and a password of 8 to 128 characters" },
        400,
      );
    }

    const { error: updateError } = await adminClient.auth.admin.updateUserById(
      userId,
      { password },
    );
    if (updateError) {
      console.error("Supabase could not update the user's password", updateError);
      return jsonResponse({ error: "Could not reset the user's password" }, 400);
    }

    return jsonResponse({ message: "Password reset successfully" }, 200);
  } catch (error) {
    console.error("Unexpected error in admin-reset-password", error);
    return jsonResponse({ error: "Unexpected server error" }, 500);
  }
});
