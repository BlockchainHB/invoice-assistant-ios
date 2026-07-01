import PDFKit
import SwiftUI

struct InvoicePreviewView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State var draft: InvoiceDraft
    @State private var pdfData = Data()
    @State private var sendError: String?
    @State private var followUpEmailsBeforePaid = 2

    var body: some View {
        @Bindable var model = model

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    emailSection
                    chargesSection
                    dueDateSection
                    paymentSection
                    sendOptionsSection

                    if !pdfData.isEmpty {
                        PDFPreview(data: pdfData)
                            .frame(height: 360)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }

                    if let sendError {
                        Label(sendError, systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.red)
                    }
                }
                .padding(20)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Invoice Preview")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Send") {
                        Task {
                            await send(model: model)
                        }
                    }
                    .disabled(!draft.isSendable || model.voiceState == .sending)
                }
            }
            .onAppear(perform: renderPDF)
            .onChange(of: draft) { _, _ in renderPDF() }
        }
    }

    private var emailSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Email")
                .font(.headline)
            TextField("Recipient email", text: $draft.recipientEmail)
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)
                .textFieldStyle(.roundedBorder)
            TextField("Subject", text: $draft.subject)
                .textFieldStyle(.roundedBorder)
            TextEditor(text: $draft.emailBody)
                .frame(minHeight: 128)
                .padding(8)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .sectionCard()
    }

    private var chargesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Charges")
                    .font(.headline)
                Spacer()
                Text(currency(draft.totalCents))
                    .font(.headline)
            }

            ForEach($draft.chargeDetails) { $charge in
                HStack(spacing: 10) {
                    TextField("Description", text: $charge.description)
                        .textFieldStyle(.roundedBorder)
                    TextField("Amount", value: centsBinding($charge.amountCents), format: .number)
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 92)
                }
            }

            Button {
                draft.chargeDetails.append(ChargeDetail(id: UUID(), description: "", amountCents: 0))
            } label: {
                Label("Add charge", systemImage: "plus.circle")
            }
        }
        .sectionCard()
    }

    private var dueDateSection: some View {
        DatePicker("Due date", selection: $draft.dueDate, displayedComponents: .date)
            .font(.headline)
            .sectionCard()
    }

    private var paymentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Payment Instructions")
                .font(.headline)
            TextEditor(text: $draft.paymentInstructions)
                .frame(minHeight: 88)
                .padding(8)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .sectionCard()
    }

    private var sendOptionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Send Options")
                .font(.headline)

            Stepper(value: $followUpEmailsBeforePaid, in: 0...5) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(followUpEmailsBeforePaid) follow-up emails before paid")
                        .font(.body)
                    Text("Simulates reminders until the payment arrives.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .sectionCard()
    }

    private func renderPDF() {
        do {
            pdfData = try model.services.pdfRenderService.render(draft: draft, profile: model.profile)
            model.invoiceDraft = draft
        } catch {
            sendError = error.localizedDescription
        }
    }

    private func send(model: AppModel) async {
        renderPDF()
        await model.sendApprovedInvoice(pdfData: pdfData, followUpEmailsBeforePaid: followUpEmailsBeforePaid)
        if model.sendReceipt != nil {
            dismiss()
        } else {
            sendError = model.errorMessage
        }
    }

    private func centsBinding(_ cents: Binding<Int>) -> Binding<Int> {
        Binding {
            cents.wrappedValue / 100
        } set: { dollars in
            cents.wrappedValue = max(0, dollars) * 100
        }
    }

    private func currency(_ cents: Int) -> String {
        (Double(cents) / 100).formatted(.currency(code: "CAD"))
    }
}

private struct PDFPreview: UIViewRepresentable {
    let data: Data

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.displayMode = .singlePageContinuous
        view.backgroundColor = .secondarySystemGroupedBackground
        return view
    }

    func updateUIView(_ uiView: PDFView, context: Context) {
        uiView.document = PDFDocument(data: data)
    }
}

private extension View {
    func sectionCard() -> some View {
        padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}
