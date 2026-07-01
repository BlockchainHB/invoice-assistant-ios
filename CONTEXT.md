# Field Invoice Assistant

A native iPhone app for wedding photographers who need to turn field meetings and shoots into reviewed invoice emails while they are away from a desk.

## Language

**Field Photographer**:
A wedding photographer who spends the workday moving between client meetings, shoots, and venues.
_Avoid_: Generic contractor, meeting attendee, small business user

**Matt**:
The first Field Photographer this product is designed around.
_Avoid_: Persona, ICP, target segment

**Field Meeting**:
An in-person client or venue appointment that appears on the Field Photographer's calendar.
_Avoid_: Event, call, job

**Calendar Match**:
The Google Calendar event AI Mode selects as the source context for an Invoice Email.
_Avoid_: Guess, appointment lookup, calendar sync

**Invoice Email**:
An email to a client with a generated invoice PDF attached.
_Avoid_: Bill, payment request, follow-up email

**AI Mode**:
The voice-first real-time conversation screen Matt opens immediately after a Field Meeting to create and review an Invoice Email.
_Avoid_: Dashboard, assistant chat, invoice builder

**Intake Turn**:
Matt's first voice message in AI Mode, where he may provide the client, service details, amounts, and sending intent in one natural statement.
_Avoid_: Prompt, command, form submission

**Invoice Preview**:
A native review screen showing the generated invoice PDF and email draft before Matt sends it.
_Avoid_: Confirmation dialog, auto-send, raw PDF viewer

**Invoice Template**:
A repeatable PDF layout that turns Matt's profile, client context, and Charge Details into the invoice attachment.
_Avoid_: Custom design per invoice, accounting template library

**Payment Instructions**:
Saved text telling the client how to pay Matt, initially by e-transfer to his email.
_Avoid_: Payment link, checkout, live payment flow

**Gmail Delivery**:
The app sending the approved Invoice Email through Matt's connected Gmail account.
_Avoid_: Draft creation, mailto link, manual copy-paste

**Charge Detail**:
One service description and amount Matt provides for the Invoice Email.
_Avoid_: Package setup, accounting data

**Follow-up Question**:
A focused AI Mode question that asks only for the next missing or uncertain invoice detail.
_Avoid_: Questionnaire, intake form, generic assistant prompt

## Relationships

- **Matt** is the initial **Field Photographer**.
- A **Field Meeting** belongs to exactly one **Field Photographer**.
- A **Calendar Match** identifies one **Field Meeting** by nearby time and attendee or email signals.
- A **Field Meeting** can produce one **Invoice Email**.
- **AI Mode** starts from a recent **Field Meeting** and guides Matt toward one **Invoice Email**.
- An **Intake Turn** can provide all required **Charge Details** or leave gaps for AI Mode to ask about.
- A **Follow-up Question** resolves the highest-priority missing detail before AI Mode asks anything else.
- An **Invoice Email** needs one or more **Charge Details** before it can be previewed.
- An **Invoice Template** generates the PDF attachment for one **Invoice Email**.
- **Payment Instructions** appear on the generated invoice PDF.
- An **Invoice Email** must pass through **Invoice Preview** before it is sent.
- **Gmail Delivery** sends one approved **Invoice Email** from Matt's connected Gmail account.

## Example dialogue

> **Dev:** "Should the app work for every calendar event?"
> **Domain expert:** "No. Start with Matt's **Field Meetings** because those are the moments when **AI Mode** should help create an **Invoice Email** quickly, then show an **Invoice Preview** before anything is sent."

## Flagged ambiguities

- "Meeting" is too broad. Resolved term: **Field Meeting**, meaning an in-person client or venue appointment on Matt's calendar.
- "AI mode screen" means **AI Mode**, not a general chat interface or a traditional invoice form.
- "Send invoice" means generate an **Invoice Preview** first; Matt sends only after explicit approval.
- "Infer by time or email" means creating a **Calendar Match** from Google Calendar, not silently choosing an uncertain client.
- "Invoice details" means one or more **Charge Details**: service descriptions and amounts; due dates can use Matt's default unless spoken.
- "Matt can dump it" means the **Intake Turn** may be complete, but AI Mode should ask follow-up questions when required details are missing or uncertain.
- Missing details should be resolved with **Follow-up Questions** in this priority order: unclear Calendar Match, missing Charge Details, missing amounts, missing due date, then preview approval.
- "Auto send" means **Gmail Delivery** after Matt approves **Invoice Preview**, not Gmail draft creation or manual handoff.
- "Simple repeatable template" means one **Invoice Template** for the hackathon build, generated locally for native preview.
- Live payment flows are out of scope for v1; use **Payment Instructions** for e-transfer instead.
