import { randomUUID } from "node:crypto";

export function buildInvoiceDraft(input = {}) {
  const chargeDetails = normalizeChargeDetails(
    input.chargeDetails?.length
      ? input.chargeDetails
      : [
          { description: "Engagement session", amountCents: 65000 },
          { description: "Travel", amountCents: 7500 }
        ]
  );
  const totalCents = chargeDetails.reduce((sum, charge) => sum + charge.amountCents, 0);
  const recipientName = input.recipientName || input.calendarMatch?.attendeeName || "Sarah and Daniel";
  const recipientEmail = input.recipientEmail || input.calendarMatch?.attendeeEmail || "client@example.com";
  const dueDate = input.dueDate || new Date(Date.now() + 7 * 24 * 60 * 60 * 1000).toISOString();
  const subject = input.subject || `Invoice for ${input.calendarMatch?.title || "photography services"}`;
  const paymentInstructions =
    input.paymentInstructions ||
    "Please send e-transfer payment to matt@example.com. Include the invoice number in the message.";

  return {
    id: input.id || randomUUID(),
    recipientEmail,
    recipientName,
    subject,
    emailBody:
      input.emailBody ||
      `Hi ${recipientName},\n\nThanks again. I've attached the invoice for ${money(totalCents)}. Payment can be sent by e-transfer using the instructions on the PDF.\n\nBest,\nMatt`,
    chargeDetails,
    totalCents,
    dueDate,
    paymentInstructions,
    calendarMatch: input.calendarMatch || null
  };
}

function normalizeChargeDetails(chargeDetails = []) {
  return chargeDetails
    .filter((charge) => charge.description && Number.isFinite(Number(charge.amountCents)))
    .map((charge) => ({
      id: charge.id || randomUUID(),
      description: String(charge.description),
      amountCents: Number(charge.amountCents)
    }));
}

function money(cents) {
  return `$${(cents / 100).toFixed(2)}`;
}
