import SwiftUI

struct CalendarEventsView: View {
    let events: [CalendarMatch]
    let selectedEventID: String?
    let openCalendar: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Label("Today’s Calendar", systemImage: "calendar")
                    .font(.headline)
                Spacer()
                Button {
                    openCalendar()
                } label: {
                    Image(systemName: "arrow.up.right")
                        .font(.caption.weight(.semibold))
                        .frame(width: 28, height: 28)
                }
                .buttonStyle(.plain)
                .glassSurface(cornerRadius: 14, interactive: true)
                .accessibilityLabel("Open calendar")

                Text("\(events.count)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .glassSurface(cornerRadius: 12)
                    .accessibilityLabel("\(events.count) events")
            }

            ForEach(events) { event in
                CalendarEventRow(event: event, isSelected: event.id == selectedEventID)

                if event.id != events.last?.id {
                    Divider()
                        .padding(.leading, 76)
                }
            }
        }
        .sectionSurface()
    }
}

struct CalendarEventRow: View {
    let event: CalendarMatch
    let isSelected: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 2) {
                Text(event.startsAt.formatted(date: .omitted, time: .shortened))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(isSelected ? Color.teal : Color.secondary)
                    .frame(width: 58, alignment: .trailing)

                Rectangle()
                    .fill(isSelected ? Color.teal : Color.secondary.opacity(0.35))
                    .frame(width: 2, height: 42)
                    .clipShape(Capsule())
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(event.title)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.primary)

                    if isSelected {
                        Text("Matched")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(Color.teal)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .glassSurface(cornerRadius: 10, tint: Color.teal.opacity(0.12))
                    }
                }

                if let attendeeName = event.attendeeName, !attendeeName.isEmpty {
                    Text(attendeeName)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }

                if let attendeeEmail = event.attendeeEmail, !attendeeEmail.isEmpty {
                    Label(attendeeEmail, systemImage: "envelope")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, 8)
    }
}

struct CalendarDayView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    let events: [CalendarMatch]
    let selectedEventID: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(Date.now.formatted(date: .complete, time: .omitted))
                            .font(.title3.weight(.semibold))
                        Text(calendarSummary)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }
                    .sectionSurface()

                    if events.isEmpty {
                        ContentUnavailableView(
                            "No events today",
                            systemImage: "calendar",
                            description: Text("Connect Google Calendar or add a meeting to see it here.")
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.top, 40)
                    } else {
                        VStack(alignment: .leading, spacing: 0) {
                            ForEach(events) { event in
                                CalendarEventRow(event: event, isSelected: event.id == selectedEventID)
                                    .padding(.vertical, 8)

                                if event.id != events.last?.id {
                                    Divider()
                                        .padding(.leading, 76)
                                }
                            }
                        }
                        .sectionSurface()
                    }
                }
                .padding(20)
            }
            .background(Color(.systemBackground))
            .navigationTitle("Calendar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .primaryAction) {
                    Button {
                        Task { await model.refreshCalendarEvents() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .accessibilityLabel("Refresh calendar")
                }
            }
        }
    }

    private var calendarSummary: String {
        if events.isEmpty {
            return "No Google Calendar events found for today."
        }
        if events.count == 1 {
            return "1 event loaded from Google Calendar."
        }
        return "\(events.count) events loaded from Google Calendar."
    }
}
