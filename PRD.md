# Field Invoice Assistant PRD

## Problem Statement

Matt is a wedding photographer who spends his day moving between client meetings, shoots, and venues. After a Field Meeting ends, he often needs to send an invoice while he is still away from a desk, but creating the invoice requires context switching: finding the calendar event, locating the client email, remembering the charge details, formatting the invoice, attaching a PDF, and sending the email.

The current pain is not that Matt lacks accounting software. The pain is that invoicing happens at the worst possible moment: in the field, on an iPhone, between appointments, while the details are fresh but his attention is split. The product must let Matt turn a short voice conversation into a reviewed Invoice Email in under a minute.

## Solution

Build a native iPhone app that opens directly into AI Mode, a real-time voice conversation screen designed for Matt's post-meeting workflow. Matt can provide the invoice details in one Intake Turn, or AI Mode can ask focused Follow-up Questions when the Calendar Match, Charge Details, recipient, amount, or due date is missing.

The app connects to Matt's Google account, uses Google Calendar to identify the relevant Field Meeting by nearby time and attendee/email signals, generates a repeatable invoice PDF from a local Invoice Template, shows a native Invoice Preview, and sends the approved Invoice Email through Gmail Delivery.

The golden path demo is:

1. Matt opens the app immediately after a Field Meeting.
2. The app opens directly into AI Mode.
3. Matt says, "Invoice Sarah and Daniel for today's engagement shoot: 650 for the session, 75 for travel, due in 7 days."
4. AI Mode creates a Calendar Match from Google Calendar.
5. AI Mode confirms the recipient and extracted Charge Details.
6. The app opens a native Invoice Preview with email body, recipient, charge rows, total, and PDF preview.
7. Matt taps Send.
8. Gmail Delivery sends the PDF invoice email from Matt's connected Gmail account.

## User Stories

1. As Matt, I want the app to open directly into AI Mode, so that I can start invoicing without navigating a dashboard.
2. As Matt, I want to speak naturally after a Field Meeting, so that I do not need to type invoice details on my iPhone.
3. As Matt, I want to provide all invoice details in one Intake Turn, so that I can send simple invoices quickly.
4. As Matt, I want AI Mode to ask Follow-up Questions only when details are missing, so that the conversation stays fast.
5. As Matt, I want AI Mode to use my recent Google Calendar events, so that it can identify the right client context.
6. As Matt, I want Calendar Match to use nearby time, so that the app can infer the Field Meeting that just ended.
7. As Matt, I want Calendar Match to use attendee and email signals, so that the app can infer the recipient when the calendar event includes one.
8. As Matt, I want AI Mode to ask me when Calendar Match is uncertain, so that invoices do not go to the wrong client.
9. As Matt, I want AI Mode to extract multiple Charge Details from one spoken sentence, so that I can include session fees, travel, rush edits, or other charges.
10. As Matt, I want the extracted Charge Details to appear as editable rows, so that I can fix the invoice before sending.
11. As Matt, I want the app to calculate the total from all Charge Details, so that the invoice amount is clear.
12. As Matt, I want the app to use a default due date when I do not say one, so that I am not asked unnecessary questions.
13. As Matt, I want to override the due date by voice, so that special client arrangements are easy to handle.
14. As Matt, I want the invoice to include saved Payment Instructions, so that clients know to pay by e-transfer.
15. As Matt, I want the invoice to include my business identity, so that the PDF looks legitimate and reusable.
16. As Matt, I want the app to generate a PDF from a repeatable Invoice Template, so that every invoice is consistent.
17. As Matt, I want to preview the generated PDF natively, so that I can catch mistakes before sending.
18. As Matt, I want to preview the recipient, subject, email body, charge rows, total, and attachment together, so that approval is informed.
19. As Matt, I want Gmail Delivery to send the approved Invoice Email, so that I do not need to manually copy text into Gmail.
20. As Matt, I want the app to send only after I approve Invoice Preview, so that the AI cannot accidentally send a wrong invoice.
21. As Matt, I want AI Mode to tell me what it found from Google Calendar, so that I trust the inferred client context.
22. As Matt, I want AI Mode to tell me when the client email is missing, so that I can provide it by voice.
23. As Matt, I want to speak an email address if it is not on the calendar invite, so that the workflow still succeeds.
24. As Matt, I want the app to remember my e-transfer instructions, so that I do not repeat them for every invoice.
25. As Matt, I want the app to remember my default due-date rule, so that common invoices are faster.
26. As Matt, I want a clean hackathon demo flow, so that the value is obvious in less than two minutes.
27. As a hackathon judge, I want to see a real-time voice interaction, so that the product feels meaningfully different from a form.
28. As a hackathon judge, I want to see a Google Calendar event used as context, so that the app feels connected to Matt's real day.
29. As a hackathon judge, I want to see a generated PDF invoice, so that the output feels real and useful.
30. As a hackathon judge, I want to see the email send through Gmail, so that the demo completes the full workflow.
31. As a developer, I want AI Mode to call app-owned tools instead of directly sending emails, so that permissions and side effects stay controlled.
32. As a developer, I want calendar matching to be isolated behind a stable interface, so that confidence rules can be tested without the voice model.
33. As a developer, I want invoice extraction to produce structured Charge Details, so that preview and PDF generation do not depend on raw transcript text.
34. As a developer, I want PDF generation to be deterministic, so that the Invoice Template can be tested with fixed invoice data.
35. As a developer, I want Gmail Delivery to require an approved invoice payload, so that no email can send before Invoice Preview approval.
36. As a developer, I want sensitive provider keys to stay off the iPhone client, so that the hackathon build is safer and easier to reason about.

## Implementation Decisions

- The product is scoped to Matt, the initial Field Photographer, rather than a generic contractor or broad invoicing app.
- The first screen is AI Mode, not a dashboard.
- The app uses a native SwiftUI iPhone client with a thin Node/Express backend.
- The SwiftUI client owns the voice-first experience, Invoice Preview, editable charge rows, local PDF generation, and final Send interaction.
- The backend owns OpenAI Realtime session minting, Google Calendar reads, and Gmail Delivery.
- The app uses Google OAuth so Calendar context and Gmail sending can come from the same connected Google account.
- Calendar Match is created from Google Calendar using nearby time and attendee/email signals.
- AI Mode must ask a Follow-up Question when Calendar Match is uncertain instead of silently choosing a weak match.
- Matt may provide multiple Charge Details in the Intake Turn.
- Charge Details are represented as structured rows with description and amount.
- Due date may be spoken; otherwise the app uses Matt's default due-date rule.
- Invoice Template is a simple repeatable PDF layout, generated locally for native preview.
- Payment Instructions are saved profile text, initially e-transfer instructions to Matt's email.
- Invoice Preview is mandatory before Gmail Delivery.
- Gmail Delivery sends the approved Invoice Email directly; it does not create a Gmail draft or open a mailto handoff.
- Live payment links, checkout flows, accounting integrations, and package catalogs are intentionally excluded from the hackathon v1.

### Proposed Modules

- **AI Mode Conversation Module**: manages realtime voice state, transcript, tool calls, Follow-up Questions, and transition to Invoice Preview.
- **Calendar Match Module**: accepts a time window and optional spoken client/email hints, returns the most likely Field Meeting plus confidence and ambiguity reasons.
- **Invoice Intent Extraction Module**: converts the Intake Turn and follow-up answers into structured recipient, Charge Details, due date, and email intent.
- **Invoice Draft Module**: validates that required fields exist, calculates totals, builds the email subject/body, and prepares preview data.
- **Invoice Template Module**: turns invoice data, Matt's profile, Charge Details, and Payment Instructions into a deterministic PDF.
- **Invoice Preview Module**: presents recipient, subject, email body, charge rows, total, and PDF preview; allows edits before send.
- **Gmail Delivery Module**: sends only approved Invoice Emails through Matt's connected Gmail account.
- **Google Auth Module**: handles Google account connection, requested scopes, token refresh, and sign-out.
- **Profile Defaults Module**: stores Matt's business identity, e-transfer Payment Instructions, and default due-date rule.

### Deep Module Opportunities

- **Calendar Match Module** should be a deep module because matching rules can become complex while exposing a simple interface: input context in, ranked match out.
- **Invoice Intent Extraction Module** should be a deep module because voice transcripts are messy while the rest of the app needs stable structured invoice data.
- **Invoice Template Module** should be a deep module because PDF layout has many details but should expose a simple render interface.
- **Gmail Delivery Module** should be a deep module because provider-specific sending and attachment encoding should be hidden behind one approved-send interface.

## Swift Native Design Foundation

The iPhone app should feel like a focused field tool, not a miniature accounting dashboard. Matt is likely standing beside a car, leaving a venue, or between appointments, so the first interaction must be large, voice-first, glanceable, and tolerant of partial information. The app should make the AI's work visible in plain language while keeping every side effect behind an explicit native control.

### Native Platform Decisions

- Target iOS 17+ for the hackathon build so the app can use modern SwiftUI, Observation, async networking, and current device compatibility without chasing newest-OS-only UI effects.
- Use a SwiftUI `App` entry point with one root `NavigationStack`. AI Mode is the root destination, and every other screen exists to support the single Invoice Email workflow.
- Use Swift Observation (`@Observable`) for app state models such as `AIConversationState`, `InvoiceDraftState`, `GoogleConnectionState`, and `SendState`.
- Keep view models on the main actor when they drive UI state; isolate backend/API clients behind protocol-shaped services so the demo can use fake calendar/Gmail data if credentials fail.
- Use `ASWebAuthenticationSession` or the Google Sign-In SDK for Google OAuth. The backend remains the token owner for Google Calendar and Gmail Delivery.
- Use `AVAudioSession` for microphone permission and audio session setup. The app should ask for microphone access at the moment Matt starts AI Mode, with copy tied to creating invoices by voice.
- Use OpenAI Realtime through a backend-minted client session. `gpt-realtime-2` is the preferred demo model because it supports realtime speech-to-speech, tool use, and stronger instruction following for voice-agent workflows.
- Use `UIGraphicsPDFRenderer` or a small PDF rendering service for deterministic local invoice PDF generation.
- Use PDFKit `PDFView` or Quick Look `QLPreviewController` for native PDF preview. PDFKit is preferable if we need the preview embedded beside editable invoice fields; Quick Look is preferable if we want a full-screen system preview quickly.

### Screen Map

- **AI Mode Root**: default launch screen with live voice state, transcript snippets, a clear microphone control, and the current Calendar Match card when available.
- **Google Connect Sheet**: one-purpose authentication sheet shown only when Google access is missing or expired.
- **Calendar Match Card**: compact surface in AI Mode showing the inferred Field Meeting, client name, event time, email, and confidence language.
- **Follow-up Question Surface**: bottom sheet or inline prompt that asks one focused question at a time, with voice as primary input and a small text fallback.
- **Invoice Preview**: full-height native sheet or pushed screen with recipient, subject, email body, editable Charge Details, total, due date, Payment Instructions, and PDF preview.
- **Send Progress**: blocking progress state after Matt taps Send, then a success receipt showing recipient, total, and sent timestamp.
- **Profile Defaults**: lightweight settings screen for Matt's business name, email, e-transfer Payment Instructions, default due-date rule, and Google connection status.

### AI Mode UI Requirements

- AI Mode opens immediately after app launch when Matt is authenticated.
- The primary control is a large microphone button with clear states: idle, listening, thinking, speaking, tool-running, ready-to-preview, and error.
- The screen should never look like a generic chat app. Transcript text is supporting evidence, not the main object.
- The AI should expose tool progress as short status lines, such as "Checking your calendar" and "Building invoice preview."
- Calendar Match confidence must be visible before preview: "I found Sarah and Daniel from your 3 PM engagement shoot."
- When details are missing, the UI should show exactly one Follow-up Question and avoid presenting a long form.
- Matt can interrupt or correct by voice before preview is generated.
- A small keyboard fallback is required for email addresses, amounts, and noisy environments.

### Invoice Preview UI Requirements

- Invoice Preview is the approval boundary. Gmail Delivery cannot run before this screen creates an approved payload.
- Recipient, subject, and email body must be visible without opening the PDF.
- Charge Details must be editable rows with description and amount fields; total updates immediately.
- The PDF preview must update after charge, due date, or Payment Instructions edits.
- The Send button is visually primary but disabled until recipient, at least one Charge Detail, total, due date, and PDF attachment are valid.
- The preview should include a Cancel/Back action that returns to AI Mode without sending.
- Errors from Gmail Delivery should keep the approved preview intact so Matt can retry instead of rebuilding the invoice.

### Visual Direction

- Use a quiet, work-focused palette: white or near-white surfaces, black text, one confident action color, and restrained status colors for success/warning/error.
- Prefer system typography and SF Symbols so the app feels native and can be built quickly.
- Keep the hero of the UI as the active voice interaction and the invoice preview, not decorative branding.
- Use list rows, forms, sheets, toolbars, and native buttons where iOS users expect them.
- Avoid card-heavy marketing layouts, dashboards, onboarding tours, and explanatory blocks.
- Use plain labels: "Send", "Preview invoice", "Connect Google", "Ask again", "Edit charges".

### Frontend Data Contracts

```swift
struct CalendarMatch: Identifiable, Codable {
    let id: String
    let title: String
    let startsAt: Date
    let endsAt: Date
    let attendeeName: String?
    let attendeeEmail: String?
    let confidence: MatchConfidence
    let reason: String
}

struct ChargeDetail: Identifiable, Codable {
    let id: UUID
    var description: String
    var amountCents: Int
}

struct InvoiceDraft: Identifiable, Codable {
    let id: UUID
    var recipientEmail: String
    var recipientName: String?
    var subject: String
    var emailBody: String
    var chargeDetails: [ChargeDetail]
    var dueDate: Date
    var paymentInstructions: String
    var calendarMatch: CalendarMatch?
}
```

### Native Frontend Build Scope

- Build a real SwiftUI shell with AI Mode root, not a web view.
- Implement fakeable service protocols for `RealtimeSessionService`, `CalendarMatchService`, `InvoiceDraftService`, `PDFRenderService`, and `GmailDeliveryService`.
- Implement one polished fake-data path first so the demo works even before Google/Gmail credentials are stable.
- Replace fake services with backend calls behind the same interfaces as integrations come online.
- Store profile defaults locally for the hackathon build using app storage or a small local persistence layer.
- Keep invoice history out of scope; after successful send, show only the send receipt for that invoice.

### Open Questions for Matt

- What business name, logo or no-logo preference, phone number, and e-transfer email should appear on the invoice PDF?
- What is Matt's default due-date rule: due on receipt, due in 7 days, due in 14 days, or custom?
- Does Matt usually invoice couples by first names, one planner contact, or a company/venue contact?
- What are the most common Charge Details for the demo: engagement shoot, wedding deposit, second shooter, travel, rush edits, album, overtime?
- Should amounts be CAD-only for the hackathon demo?
- Should the email body sound warm and personal, or short and operational?
- Does Matt want invoice numbers in v1, and if so should they be timestamp-based for the demo?
- What is the one real calendar example we can safely recreate for judging?

### Native Documentation Notes

- Apple Human Interface Guidelines support using platform conventions for iOS design, clear writing, privacy timing, sheets for scoped tasks, and SF Symbols for recognizable controls.
- Apple SwiftUI documentation supports `NavigationStack` for stack-based app navigation and Observation for keeping app data connected to views.
- Apple AVFAudio documentation supports explicit microphone permission and audio session setup for voice capture.
- Apple AuthenticationServices documentation supports web-service authentication flows through `ASWebAuthenticationSession`.
- Apple PDFKit, Quick Look, and UIKit PDF renderer documentation support native PDF generation and preview options.
- OpenAI model documentation identifies `gpt-realtime-2` as the preferred realtime voice model for complex voice-agent workflows with tool use.

## Testing Decisions

- Good tests should verify external behavior: what match is selected, what invoice data is extracted, what PDF/email payload is produced, and whether Gmail Delivery refuses unapproved sends.
- Tests should avoid asserting model phrasing, internal prompt wording, UI implementation details, or private helper function structure.
- Calendar Match should be tested with fixed fake calendar events covering recent event, ambiguous events, missing attendee email, spoken email override, and no confident match.
- Invoice Intent Extraction should be tested with representative Intake Turns covering one charge, multiple charges, missing amount, missing client, spoken due date, and default due date.
- Invoice Draft should be tested for totals, required-field validation, subject/body generation, and approved preview payload shape.
- Invoice Template should be tested with deterministic sample invoice data and visual or snapshot checks where practical.
- Gmail Delivery should be tested with a fake Gmail client to prove it sends approved payloads and rejects unapproved payloads.
- AI Mode Conversation should be tested at the state-machine level, not by asserting exact voice model output.
- Native UI should receive lightweight manual demo QA for the golden path because the hackathon timeline prioritizes working end-to-end flow over exhaustive automation.

## Out of Scope

- Live payment flows.
- Stripe, Square, QuickBooks, Wave, or accounting integrations.
- Gmail draft creation as the primary workflow.
- Generic contractor support beyond Matt's wedding photography use case.
- Multi-user teams.
- Full invoice history and reconciliation.
- Tax automation.
- Discount rules.
- Deposits and payment schedules.
- Package catalogs.
- Client CRM.
- Contact search beyond Google Calendar attendee/email inference and spoken fallback.
- Android, web, or PWA clients.
- Complex custom invoice design tools.
- Sending without Invoice Preview approval.

## Further Notes

- The hackathon story should stay anchored on Matt leaving a Field Meeting and wanting the invoice sent before he drives away.
- The product should feel like a native iPhone voice workflow, not accounting software.
- AI Mode should be confident but constrained: it can infer, ask, and prepare; it cannot send until Matt approves Invoice Preview.
- The first demo should optimize for one polished golden path rather than broad invoice feature coverage.
- The app can use OpenAI Realtime for the real-time voice conversation, with the backend minting sessions and exposing app tools for calendar matching and invoice preparation.
- The app should make its confidence visible in plain language: "I found Sarah and Daniel from your 3 PM engagement shoot."
