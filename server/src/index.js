import cors from "cors";
import express from "express";
import { google } from "googleapis";
import { listTodayCalendarMatches } from "./calendar.js";
import { config } from "./config.js";
import { buildRawEmail } from "./email.js";
import {
  authedGoogleClient,
  buildGoogleAuthURL,
  exchangeGoogleCode,
  hasGoogleTokens,
  loadGoogleTokens
} from "./googleAuth.js";
import { homePageHTML } from "./homePage.js";
import { buildInvoiceDraft } from "./invoiceDraft.js";
import { createRealtimeSession, transcribeAudio } from "./openai.js";

const app = express();

app.use(cors());
app.use(express.json({ limit: "12mb" }));

app.get("/", (_req, res) => {
  res.type("html").send(homePageHTML());
});

app.get("/health", (_req, res) => {
  res.json({
    ok: true,
    googleConnected: hasGoogleTokens(),
    appOrigin: config.appOrigin
  });
});

app.get("/auth/google", (req, res, next) => {
  try {
    res.redirect(buildGoogleAuthURL(config.google, req.query.state || "field-invoice"));
  } catch (error) {
    next(error);
  }
});

app.get("/auth/google/callback", async (req, res, next) => {
  try {
    await exchangeGoogleCode(config.google, req.query.code, config.googleTokenPath);
    res.redirect(`${config.appOrigin}?connected=google`);
  } catch (error) {
    next(error);
  }
});

app.get("/calendar/recent", async (_req, res, next) => {
  try {
    const matches = await listTodayCalendarMatches(authedGoogleClient(config.google));
    res.json({ matches });
  } catch (error) {
    next(error);
  }
});

app.post("/invoices/prepare", (req, res) => {
  res.json({ draft: buildInvoiceDraft(req.body) });
});

app.post("/voice/transcribe", async (req, res, next) => {
  try {
    const text = await transcribeAudio({
      apiKey: config.openaiApiKey,
      audioBase64: req.body?.audioBase64,
      filename: req.body?.filename
    });
    res.json({ text });
  } catch (error) {
    next(error);
  }
});

app.post("/gmail/send", async (req, res, next) => {
  try {
    const { approved, recipientEmail, subject, emailBody, pdfBase64, filename } = req.body;
    if (!approved) {
      throw badRequest("Invoice preview must be approved before Gmail Delivery");
    }
    if (!recipientEmail || !subject || !emailBody || !pdfBase64) {
      throw badRequest("Missing recipientEmail, subject, emailBody, or pdfBase64");
    }

    const gmail = google.gmail({ version: "v1", auth: authedGoogleClient(config.google) });
    const raw = buildRawEmail({
      to: recipientEmail,
      subject,
      body: emailBody,
      pdfBase64,
      filename
    });
    const result = await gmail.users.messages.send({
      userId: "me",
      requestBody: { raw }
    });

    res.json({
      sent: true,
      messageId: result.data.id,
      sentAt: new Date().toISOString()
    });
  } catch (error) {
    next(error);
  }
});

app.post("/realtime/session", async (_req, res, next) => {
  try {
    res.json(await createRealtimeSession(config.openaiApiKey));
  } catch (error) {
    next(error);
  }
});

app.use((error, _req, res, _next) => {
  const status = error.status || 500;
  res.status(status).json({
    error: error.message || "Unexpected server error"
  });
});

function badRequest(message) {
  const error = new Error(message);
  error.status = 400;
  return error;
}

await loadGoogleTokens(config.googleTokenPath);

app.listen(config.port, () => {
  console.log(`Field Invoice Assistant server listening on http://localhost:${config.port}`);
});
