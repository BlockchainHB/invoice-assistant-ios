import { google } from "googleapis";

export async function listTodayCalendarMatches(auth) {
  const calendar = google.calendar({ version: "v3", auth });
  const timeMin = calendarBoundary(0, 0, 0, 0, 0).toISOString();
  const timeMax = calendarBoundary(0, 23, 59, 59, 999).toISOString();
  const result = await calendar.events.list({
    calendarId: "primary",
    timeMin,
    timeMax,
    singleEvents: true,
    orderBy: "startTime",
    maxResults: 20
  });

  return (result.data.items || []).map(normalizeCalendarEvent);
}

function normalizeCalendarEvent(event) {
  const attendee = event.attendees?.find((person) => person.email && !person.self);

  return {
    id: event.id,
    title: event.summary || "Untitled field meeting",
    startsAt: normalizeCalendarTimestamp(event.start?.dateTime || event.start?.date, calendarBoundary(0, 0, 0, 0, 0)),
    endsAt: normalizeCalendarTimestamp(event.end?.dateTime || event.end?.date, calendarBoundary(0, 23, 59, 59, 999)),
    attendeeName: attendee?.displayName || null,
    attendeeEmail: attendee?.email || null,
    confidence: attendee?.email ? "high" : "medium",
    reason: attendee?.email
      ? "Matched by nearby time and attendee email."
      : "Matched by nearby time; attendee email is missing."
  };
}

function calendarBoundary(daysFromNow, hour, minute, second, millisecond) {
  const date = new Date();
  date.setDate(date.getDate() + daysFromNow);
  date.setHours(hour, minute, second, millisecond);
  return date;
}

function normalizeCalendarTimestamp(value, fallbackDate) {
  if (!value) {
    return fallbackDate.toISOString();
  }
  return new Date(value).toISOString();
}
