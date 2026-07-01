import dotenv from "dotenv";
import path from "node:path";

dotenv.config({ path: ".env.local" });
dotenv.config();

const tokenDir = path.join(process.cwd(), ".tokens");

export const config = {
  port: Number(process.env.PORT || 8787),
  appOrigin: process.env.APP_ORIGIN || "fieldinvoiceassistant://auth",
  openaiApiKey: process.env.OPENAI_API_KEY,
  google: {
    clientId: process.env.GOOGLE_CLIENT_ID,
    clientSecret: process.env.GOOGLE_CLIENT_SECRET,
    redirectUri: process.env.GOOGLE_REDIRECT_URI
  },
  googleTokenPath: path.join(tokenDir, "google-tokens.json")
};

export function requireConfigValue(name, value) {
  if (value) {
    return value;
  }

  const error = new Error(`Missing ${name}`);
  error.status = 500;
  throw error;
}
