# Field Invoice Assistant Implementation Issues

Source: [PRD.md](./PRD.md)

These issues are written as tracer-bullet vertical slices. Each slice should produce something independently demoable or verifiable across the SwiftUI client, thin Node/Express backend, provider boundary, and tests where relevant.

## Proposed Breakdown

1. **Open AI Mode with a working app/backend handshake**
   - **Type**: AFK
   - **Blocked by**: None
   - **User stories covered**: 1, 26, 27, 31, 36

2. **Create a native Invoice Preview from sample Charge Details**
   - **Type**: AFK
   - **Blocked by**: 1
   - **User stories covered**: 10, 11, 14, 15, 16, 17, 18, 24, 25, 34

3. **Connect Google and show a Calendar Match in AI Mode**
   - **Type**: HITL
   - **Blocked by**: 1
   - **User stories covered**: 5, 6, 7, 8, 21, 22, 28, 32

4. **Turn an Intake Turn into an editable Invoice Preview**
   - **Type**: AFK
   - **Blocked by**: 2, 3
   - **User stories covered**: 2, 3, 9, 10, 11, 12, 13, 23, 31, 33

5. **Ask Follow-up Questions for missing or uncertain invoice details**
   - **Type**: AFK
   - **Blocked by**: 4
   - **User stories covered**: 4, 8, 12, 13, 22, 23, 33

6. **Send an approved Invoice Email through Gmail Delivery**
   - **Type**: HITL
   - **Blocked by**: 2, 3
   - **User stories covered**: 19, 20, 30, 35, 36

7. **Wire OpenAI Realtime into the golden path**
   - **Type**: HITL
   - **Blocked by**: 4, 5
   - **User stories covered**: 1, 2, 3, 4, 21, 27, 31, 33, 36

8. **Run the complete Matt golden path demo**
   - **Type**: HITL
   - **Blocked by**: 5, 6, 7
   - **User stories covered**: 1-36

## Review Questions

- Does the granularity feel right for the hackathon, or should the Realtime and Google slices be split smaller?
- Are the HITL slices correct: Google setup, Gmail sending, Realtime voice, and final live demo?
- Should Gmail Delivery be allowed to use a fake sender in development, or must the first implementation send through a real connected Gmail account?

---

## Issue 1: Open AI Mode with a working app/backend handshake

### What to build

Build the first runnable tracer bullet: a SwiftUI iPhone app that opens directly into AI Mode and can reach the thin Node/Express backend. The AI Mode screen should show a minimal real-time conversation surface with microphone-ready UI, a status indicator, and a backend-backed session bootstrap response. This does not need real voice or Google yet; it proves the native app and backend can talk through the shape the rest of the product will use.

### Acceptance criteria

- [ ] Launching the iPhone app opens directly into AI Mode, not a dashboard.
- [ ] AI Mode can call the backend and display whether session bootstrap succeeded.
- [ ] Backend exposes a health/session-bootstrap endpoint with no provider secrets sent to the client.
- [ ] The UI includes a microphone/action affordance and a conversation transcript area, even if backed by mocked messages.
- [ ] A basic client or backend test verifies the handshake response shape.
- [ ] Local setup instructions document how to run the app and backend together.

### Blocked by

None - can start immediately.

---

## Issue 2: Create a native Invoice Preview from sample Charge Details

### What to build

Create the native Invoice Preview path using sample data before any AI or Google integration. The app should take sample Matt profile defaults, sample client context, multiple Charge Details, and Payment Instructions, then render editable charge rows, total, email subject/body, and a generated PDF from the repeatable Invoice Template.

### Acceptance criteria

- [ ] Invoice Preview shows recipient, subject, email body, charge rows, total, due date, and PDF preview.
- [ ] Charge Details are editable before send.
- [ ] Multiple Charge Details calculate a correct total.
- [ ] Payment Instructions appear on the generated PDF.
- [ ] Matt's business identity appears on the generated PDF.
- [ ] The generated PDF uses one repeatable Invoice Template.
- [ ] A deterministic sample invoice test verifies total calculation and invoice data used for PDF generation.

### Blocked by

- Issue 1: Open AI Mode with a working app/backend handshake

---

## Issue 3: Connect Google and show a Calendar Match in AI Mode

### What to build

Add Google connection for the hackathon account and use Google Calendar to produce a Calendar Match from nearby time and attendee/email signals. AI Mode should show the selected Field Meeting in plain language, including the client name and email when available, and should surface uncertainty instead of silently choosing a weak match.

### Acceptance criteria

- [ ] Matt can connect a Google account with Calendar read access.
- [ ] Backend can fetch recent Google Calendar events for the connected account.
- [ ] Calendar Match selects a likely Field Meeting from nearby time.
- [ ] Calendar Match includes attendee/email signals when present.
- [ ] AI Mode displays the matched Field Meeting in plain language.
- [ ] AI Mode displays an uncertainty state when no confident Calendar Match exists.
- [ ] Tests cover recent match, ambiguous events, missing attendee email, spoken email hint, and no confident match using fake calendar events.

### Blocked by

- Issue 1: Open AI Mode with a working app/backend handshake

---

## Issue 4: Turn an Intake Turn into an editable Invoice Preview

### What to build

Let Matt provide an Intake Turn that includes service descriptions, amounts, due date, and optional recipient hints. The app should convert that natural statement into structured Charge Details and invoice draft data, combine it with Calendar Match context, and open Invoice Preview with editable rows.

### Acceptance criteria

- [ ] Matt can provide an Intake Turn as text input or a temporary voice-transcript field while Realtime wiring is still in progress.
- [ ] The system extracts one or more Charge Details with description and amount.
- [ ] The system uses Calendar Match for recipient context when available.
- [ ] A spoken due date overrides the default due-date rule.
- [ ] Missing due date falls back to Matt's default due-date rule.
- [ ] Successful extraction opens Invoice Preview with editable structured rows.
- [ ] Tests cover one charge, multiple charges, spoken due date, default due date, and spoken recipient/email override.

### Blocked by

- Issue 2: Create a native Invoice Preview from sample Charge Details
- Issue 3: Connect Google and show a Calendar Match in AI Mode

---

## Issue 5: Ask Follow-up Questions for missing or uncertain invoice details

### What to build

Add the guided repair loop in AI Mode. When the Intake Turn or Calendar Match is incomplete, AI Mode should ask one focused Follow-up Question at a time using the agreed priority order: unclear Calendar Match, missing Charge Details, missing amounts, missing due date, then preview approval.

### Acceptance criteria

- [ ] AI Mode asks about Calendar Match first when the Field Meeting is uncertain.
- [ ] AI Mode asks for Charge Details when no charges were provided.
- [ ] AI Mode asks for missing amounts when a service was named without a price.
- [ ] AI Mode asks for due date only when no spoken due date or default due-date rule is available.
- [ ] AI Mode opens Invoice Preview once required details are resolved.
- [ ] The repair loop never asks a generic questionnaire-style prompt.
- [ ] State-machine tests verify the Follow-up Question priority order.

### Blocked by

- Issue 4: Turn an Intake Turn into an editable Invoice Preview

---

## Issue 6: Send an approved Invoice Email through Gmail Delivery

### What to build

Implement Gmail Delivery so the approved Invoice Email sends directly through Matt's connected Gmail account with the generated PDF attached. Gmail Delivery must be impossible before Invoice Preview approval, and it must not create a Gmail draft or open a mailto handoff.

### Acceptance criteria

- [ ] Google connection includes Gmail send capability for the connected account.
- [ ] Invoice Preview has a Send action that requires explicit Matt approval.
- [ ] Gmail Delivery sends the approved recipient, subject, email body, and PDF attachment.
- [ ] The app displays success and failure states after send.
- [ ] Gmail Delivery refuses unapproved invoice payloads.
- [ ] A fake Gmail client test verifies approved-send and reject-unapproved behavior.
- [ ] Development docs explain how to test Gmail Delivery safely during the hackathon.

### Blocked by

- Issue 2: Create a native Invoice Preview from sample Charge Details
- Issue 3: Connect Google and show a Calendar Match in AI Mode

---

## Issue 7: Wire OpenAI Realtime into the golden path

### What to build

Replace the temporary transcript/intake path with real OpenAI Realtime voice interaction. The backend should mint realtime sessions and expose app-owned tools for Calendar Match and invoice preparation. AI Mode should feel like a live conversation, but side effects remain controlled by the app: the model can infer, ask, and prepare; it cannot send email directly.

### Acceptance criteria

- [ ] Backend mints an OpenAI Realtime session without exposing provider keys to the client.
- [ ] AI Mode can start a real-time voice conversation.
- [ ] The model can use app-owned tool calls for Calendar Match and invoice preparation.
- [ ] The model can ask Follow-up Questions through the existing repair loop.
- [ ] The model can trigger transition into Invoice Preview when invoice data is complete.
- [ ] The model cannot invoke Gmail Delivery directly.
- [ ] A manual test script covers the spoken golden path from Intake Turn to Invoice Preview.

### Blocked by

- Issue 4: Turn an Intake Turn into an editable Invoice Preview
- Issue 5: Ask Follow-up Questions for missing or uncertain invoice details

---

## Issue 8: Run the complete Matt golden path demo

### What to build

Polish and verify the full hackathon demo: Matt opens the app after a Field Meeting, speaks the invoice request in AI Mode, the app creates a Calendar Match, extracts multiple Charge Details, opens Invoice Preview, generates the invoice PDF, and sends the approved Invoice Email through Gmail Delivery.

### Acceptance criteria

- [ ] Demo Google Calendar contains a realistic Field Meeting for Sarah and Daniel with an attendee email.
- [ ] Matt can say: "Invoice Sarah and Daniel for today's engagement shoot: 650 for the session, 75 for travel, due in 7 days."
- [ ] AI Mode states the Calendar Match in plain language.
- [ ] Invoice Preview shows the correct recipient, charge rows, total, due date, email body, and PDF.
- [ ] The PDF includes Matt's profile and e-transfer Payment Instructions.
- [ ] Send delivers a real email through Gmail Delivery.
- [ ] The full demo can be completed in under two minutes.
- [ ] A final manual QA checklist records pass/fail for app launch, voice, calendar match, preview, PDF, and send.

### Blocked by

- Issue 5: Ask Follow-up Questions for missing or uncertain invoice details
- Issue 6: Send an approved Invoice Email through Gmail Delivery
- Issue 7: Wire OpenAI Realtime into the golden path
