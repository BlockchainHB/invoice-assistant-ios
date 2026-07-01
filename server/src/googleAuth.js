import fs from "node:fs/promises";
import path from "node:path";
import { google } from "googleapis";
import { requireConfigValue } from "./config.js";

let googleTokens = null;

export async function loadGoogleTokens(tokenPath) {
  try {
    const raw = await fs.readFile(tokenPath, "utf8");
    googleTokens = JSON.parse(raw);
  } catch (error) {
    if (error.code !== "ENOENT") {
      console.warn("Could not load Google tokens:", error.message);
    }
  }
}

export function hasGoogleTokens() {
  return Boolean(googleTokens);
}

export function buildGoogleAuthURL(config, state = "field-invoice") {
  return oauthClient(config).generateAuthUrl({
    access_type: "offline",
    prompt: "consent",
    scope: [
      "openid",
      "email",
      "profile",
      "https://www.googleapis.com/auth/calendar.readonly",
      "https://www.googleapis.com/auth/gmail.send"
    ],
    state
  });
}

export async function exchangeGoogleCode(config, code, tokenPath) {
  if (!code) {
    const error = new Error("Missing OAuth code");
    error.status = 400;
    throw error;
  }

  const client = oauthClient(config);
  const { tokens } = await client.getToken(String(code));
  googleTokens = tokens;
  await saveGoogleTokens(tokenPath, tokens);
}

export function authedGoogleClient(config) {
  if (!googleTokens) {
    const error = new Error("Google account is not connected");
    error.status = 401;
    throw error;
  }

  const client = oauthClient(config);
  client.setCredentials(googleTokens);
  return client;
}

function oauthClient(config) {
  return new google.auth.OAuth2(
    requireConfigValue("GOOGLE_CLIENT_ID", config.clientId),
    requireConfigValue("GOOGLE_CLIENT_SECRET", config.clientSecret),
    requireConfigValue("GOOGLE_REDIRECT_URI", config.redirectUri)
  );
}

async function saveGoogleTokens(tokenPath, tokens) {
  await fs.mkdir(path.dirname(tokenPath), { recursive: true, mode: 0o700 });
  await fs.writeFile(tokenPath, JSON.stringify(tokens, null, 2), { mode: 0o600 });
}
