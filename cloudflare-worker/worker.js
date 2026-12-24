// Cloudflare Worker: Secure Gemini AI Proxy for "Angel's Camp: The Celebrated Jumping Frog"
// Keeps your GEMINI_API_KEY completely private on Cloudflare while giving students
// automatic live AI conversations at https://mkassorla.github.io/angels-camp-jumping-frog/
//
// SETUP IN CLOUDFLARE DASHBOARD (Free Tier — 100,000 requests/day):
// 1. Workers & Pages -> Create -> Create Worker -> Name it "angels-camp-ai" -> Deploy
// 2. Click "Edit code", paste this entire file, and click "Deploy"
// 3. Go to Settings -> Variables and Secrets -> Add -> Type: Secret
//    Name: GEMINI_API_KEY   |   Value: your AIza... key from Google AI Studio -> Deploy
// 4. Copy your Worker URL (e.g. https://angels-camp-ai.<your-name>.workers.dev)

const ALLOWED_ORIGINS = [
  "https://mkassorla.github.io",
  "http://localhost:8000",
  "http://127.0.0.1:8000",
];

const MODEL = "gemini-2.5-flash";

function corsHeaders(origin) {
  const allowed = ALLOWED_ORIGINS.includes(origin) ? origin : ALLOWED_ORIGINS[0];
  return {
    "Access-Control-Allow-Origin": allowed,
    "Access-Control-Allow-Methods": "POST, OPTIONS",
    "Access-Control-Allow-Headers": "Content-Type",
    "Access-Control-Max-Age": "86400",
  };
}

export default {
  async fetch(request, env) {
    const origin = request.headers.get("Origin") || "";
    const headers = corsHeaders(origin);

    // Handle browser CORS preflight
    if (request.method === "OPTIONS") {
      return new Response(null, { status: 204, headers });
    }

    // Friendly health check if opened directly in a browser tab
    if (request.method === "GET") {
      const configured = Boolean(env.GEMINI_API_KEY && env.GEMINI_API_KEY.trim());
      return new Response(
        JSON.stringify({
          ok: true,
          service: "Angel's Camp Gemini Proxy",
          model: MODEL,
          key_configured: configured,
        }),
        { status: 200, headers: { ...headers, "Content-Type": "application/json" } }
      );
    }

    if (request.method !== "POST") {
      return new Response(JSON.stringify({ error: "Method not allowed" }), {
        status: 405,
        headers: { ...headers, "Content-Type": "application/json" },
      });
    }

    // Lock usage strictly to Michelle's GitHub Pages site (and localhost testing)
    if (origin && !ALLOWED_ORIGINS.includes(origin)) {
      return new Response(JSON.stringify({ error: "Origin not allowed" }), {
        status: 403,
        headers: { ...headers, "Content-Type": "application/json" },
      });
    }

    const apiKey = (env.GEMINI_API_KEY || "").trim();
    if (!apiKey) {
      return new Response(
        JSON.stringify({ error: "GEMINI_API_KEY secret is not configured in Cloudflare." }),
        { status: 500, headers: { ...headers, "Content-Type": "application/json" } }
      );
    }

    let body;
    try {
      const raw = await request.text();
      if (raw.length > 24000) {
        return new Response(JSON.stringify({ error: "Payload too large" }), {
          status: 413,
          headers: { ...headers, "Content-Type": "application/json" },
        });
      }
      body = JSON.parse(raw);
    } catch {
      return new Response(JSON.stringify({ error: "Invalid JSON" }), {
        status: 400,
        headers: { ...headers, "Content-Type": "application/json" },
      });
    }

    // Enforce safe classroom caps on output tokens & model choice
    const safePayload = {
      system_instruction: body.system_instruction,
      contents: Array.isArray(body.contents) ? body.contents.slice(-10) : [],
      generationConfig: {
        temperature: 0.78,
        maxOutputTokens: 450,
        thinkingConfig: { thinkingBudget: 0 },
      },
    };

    const geminiUrl = `https://generativelanguage.googleapis.com/v1beta/models/${MODEL}:generateContent?key=${encodeURIComponent(apiKey)}`;

    try {
      const upstream = await fetch(geminiUrl, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(safePayload),
      });
      const text = await upstream.text();
      return new Response(text, {
        status: upstream.status,
        headers: { ...headers, "Content-Type": "application/json" },
      });
    } catch (err) {
      return new Response(
        JSON.stringify({ error: "Upstream Gemini request failed", detail: String(err) }),
        { status: 502, headers: { ...headers, "Content-Type": "application/json" } }
      );
    }
  },
};
