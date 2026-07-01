# Invoice Assistant

A small native iPhone prototype that turns a photographer's post-meeting voice note into an invoice preview, PDF attachment, and Gmail send.

This started as a simple 1-hour Cursor hackathon project. The hackathon goal was not to build an accounting platform; it was to prove that a field worker could leave an in-person meeting, talk to their phone, review an invoice, and send it before the context disappeared.

![Invoice Assistant home screen](docs/images/field-invoice-assistant-home.png)

## Original Problem

Matt is a wedding photographer who spends the day moving between client meetings, shoots, and venues. After an in-person field meeting, he often needs to invoice someone while he is still away from a desk.

The annoying part is not the invoice math. It is the context switching:

- find the calendar event
- identify the right client email
- remember the charges
- write the email
- generate a PDF
- attach it
- send it through Gmail

The hackathon idea was: open a native iPhone app, press Start, say the details, let the app infer the calendar context, preview the invoice, then send.

## What It Does

- Native SwiftUI iPhone app
- Voice intake using the iPhone microphone
- OpenAI-backed transcription through a thin Node backend
- Google Calendar lookup for today's events
- Gmail send for approved invoice emails
- Editable native invoice preview
- Local PDF generation with `UIGraphicsPDFRenderer`
- Simulated payment-received notification after send
- iOS 26 Liquid Glass styling where available, with older-iOS fallbacks

## What It Is Not

- Not a production invoicing system
- Not a full bookkeeping app
- Not a payment processor
- Not a multi-user SaaS
- Not a polished App Store product

It is a focused prototype for one workflow: a wedding photographer in the field turning a voice note into a reviewed invoice email.

## Architecture

```text
ios/
  FieldInvoiceAssistant/
    Screens/          SwiftUI screens and small view components
    Services/         App model, service protocols, backend client, demo services
    Models/           Invoice, calendar, voice, and profile data models
    PDF/              Deterministic invoice PDF renderer
    Resources/        Info.plist and app assets
  project.yml         XcodeGen source of truth

server/
  src/
    index.js          Express route wiring
    calendar.js       Google Calendar event normalization
    googleAuth.js     OAuth and token storage
    invoiceDraft.js   Deterministic invoice draft builder
    email.js          Gmail MIME payload builder
    openai.js         OpenAI transcription and realtime session helpers
  .env.example        Local environment template
```

The iOS client owns the native flow, editing, PDF rendering, and explicit Send button. The backend owns secrets, Google OAuth, Calendar reads, Gmail sending, and OpenAI API calls.

## Requirements

- macOS with Xcode
- XcodeGen
- Node.js 20+
- Google Cloud OAuth client with Calendar readonly and Gmail send scopes
- OpenAI API key

Install XcodeGen:

```bash
brew install xcodegen
```

## Backend Setup

```bash
cd server
npm install
cp .env.example .env.local
```

Fill in `server/.env.local`:

```bash
GOOGLE_CLIENT_ID=
GOOGLE_CLIENT_SECRET=
GOOGLE_REDIRECT_URI=http://localhost:8787/auth/google/callback
OPENAI_API_KEY=
APP_ORIGIN=fieldinvoiceassistant://auth
PORT=8787
```

Run the backend:

```bash
npm run dev
```

Check health:

```bash
curl http://localhost:8787/health
```

Connect Google in a browser:

```text
http://localhost:8787/auth/google
```

The backend stores local Google tokens in `server/.tokens/`, which is intentionally ignored.

## iOS Setup

Generate the local Xcode project:

```bash
cd ios
xcodegen generate
open FieldInvoiceAssistant.xcodeproj
```

Run the app on a simulator from Xcode, or build from the repo root:

```bash
xcodebuild -project ios/FieldInvoiceAssistant.xcodeproj \
  -scheme FieldInvoiceAssistant \
  -destination 'generic/platform=iOS Simulator' \
  build
```

For a physical iPhone, expose the backend with a tunnel such as ngrok and set the app's Backend URL in Settings. Your Google OAuth redirect URI must match the public tunnel URL:

```text
https://YOUR_TUNNEL_URL/auth/google/callback
```

## Demo Flow

1. Start the backend.
2. Connect Google from `/auth/google`.
3. Launch the iPhone app.
4. Tap Start after a meeting.
5. Speak something like:

```text
Invoice Sarah and Daniel for today's engagement shoot: 650 for the session and 75 for travel, due in 7 days.
```

6. The app transcribes the note, matches today's calendar event, and opens an invoice preview.
7. Edit the recipient, email body, charges, due date, or payment instructions.
8. Choose how many simulated follow-up emails happen before payment is received.
9. Tap Send.
10. Gmail sends the PDF invoice and the app simulates a payment-received notification.

## Security Notes

- Do not commit `.env.local`, `.tokens/`, generated Xcode projects, or runtime artifacts.
- If an API key or OAuth secret was ever pasted into a chat or livestream, rotate it.
- The iPhone client should not hold provider secrets; keep OpenAI and Google credentials on the backend.

## Status

This repo is intentionally small and hackathon-shaped, but the code has been cleaned up into separable SwiftUI views and backend modules so it is readable enough to publish, fork, and learn from.
