import { createClient } from "npm:@supabase/supabase-js@2";

const supabaseUrl = Deno.env.get("SUPABASE_URL");
const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
const anonKey = Deno.env.get("SUPABASE_ANON_KEY");

function jsonResponse(body: { valid: boolean }, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

async function hashLicenseKey(key: string): Promise<string> {
  const bytes = new TextEncoder().encode(key.trim());
  const digest = await crypto.subtle.digest("SHA-256", bytes);
  return Array.from(new Uint8Array(digest), (byte) =>
    byte.toString(16).padStart(2, "0")
  ).join("");
}

Deno.serve(async (request: Request): Promise<Response> => {
  if (request.method !== "POST") {
    return jsonResponse({ valid: false }, 405);
  }
  if (!supabaseUrl || !serviceRoleKey || !anonKey) {
    return jsonResponse({ valid: false }, 503);
  }
  if (
    request.headers.get("apikey") !== anonKey ||
    request.headers.get("authorization") !== `Bearer ${anonKey}`
  ) {
    return jsonResponse({ valid: false }, 401);
  }

  const contentType = request.headers.get("content-type") ?? "";
  let licenseKey: string | null = null;
  try {
    if (contentType.includes("application/x-www-form-urlencoded")) {
      licenseKey = new URLSearchParams(await request.text()).get("licenseKey");
    } else if (contentType.includes("application/json")) {
      const body: unknown = await request.json();
      if (
        typeof body === "object" &&
        body !== null &&
        "licenseKey" in body &&
        typeof body.licenseKey === "string"
      ) {
        licenseKey = body.licenseKey;
      }
    } else {
      return jsonResponse({ valid: false }, 415);
    }
  } catch {
    return jsonResponse({ valid: false }, 400);
  }

  if (!licenseKey || licenseKey.trim().length === 0) {
    return jsonResponse({ valid: false }, 400);
  }

  const supabase = createClient(supabaseUrl, serviceRoleKey, {
    auth: { autoRefreshToken: false, persistSession: false },
  });
  const keyHash = await hashLicenseKey(licenseKey);
  const { data, error } = await supabase
    .from("licenses")
    .select("active, expires_at, revoked_at")
    .eq("key_hash", keyHash)
    .maybeSingle();

  if (error) {
    console.error("License lookup failed:", error.message);
    return jsonResponse({ valid: false }, 500);
  }
  const now = Date.now();
  const valid = data !== null &&
    data.active === true &&
    data.revoked_at === null &&
    (data.expires_at === null || Date.parse(data.expires_at) > now);
  return jsonResponse({ valid });
});
