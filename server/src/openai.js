import { requireConfigValue } from "./config.js";

export async function transcribeAudio({ apiKey, audioBase64, filename = "field-invoice.m4a" }) {
  if (!audioBase64) {
    const error = new Error("audioBase64 is required");
    error.status = 400;
    throw error;
  }

  const audioBuffer = Buffer.from(audioBase64, "base64");
  const form = new FormData();
  form.append("model", "gpt-4o-mini-transcribe");
  form.append("file", new Blob([audioBuffer], { type: "audio/mp4" }), filename);

  const payload = await openAIRequest({
    apiKey,
    url: "https://api.openai.com/v1/audio/transcriptions",
    body: form
  });

  return payload.text || "";
}

export async function createRealtimeSession(apiKey) {
  const payload = await openAIRequest({
    apiKey,
    url: "https://api.openai.com/v1/realtime/client_secrets",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      session: {
        type: "realtime",
        model: "gpt-realtime-2",
        instructions:
          "You are AI Mode for Matt, a wedding photographer. Help turn a recent field meeting into a reviewed invoice email. Ask one focused follow-up question at a time. Never send email directly."
      }
    })
  });

  return {
    ...payload,
    model: payload.session?.model || "gpt-realtime-2",
    expiresAt: payload.expires_at || payload.client_secret?.expires_at || null
  };
}

async function openAIRequest({ apiKey, url, headers = {}, body }) {
  const response = await fetch(url, {
    method: "POST",
    headers: {
      Authorization: `Bearer ${requireConfigValue("OPENAI_API_KEY", apiKey)}`,
      ...headers
    },
    body
  });
  const payload = await response.json();

  if (!response.ok) {
    const error = new Error(payload.error?.message || "OpenAI request failed");
    error.status = response.status;
    throw error;
  }

  return payload;
}
