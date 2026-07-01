import SwiftUI

struct AppSettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    var body: some View {
        @Bindable var model = model

        NavigationStack {
            Form {
                Section("Google") {
                    HStack {
                        Label(model.googleConnected ? "Connected" : "Not connected", systemImage: model.googleConnected ? "checkmark.circle.fill" : "link")
                            .foregroundStyle(model.googleConnected ? .green : .secondary)
                        Spacer()
                        Button("Connect") {
                            if let url = model.googleAuthURL {
                                openURL(url)
                            }
                        }
                    }
                }

                Section("Backend") {
                    TextField("Backend URL", text: Binding {
                        model.backendBaseURL
                    } set: { value in
                        model.updateBackendBaseURL(value)
                    })
                    .textInputAutocapitalization(.never)
                    .keyboardType(.URL)
                    .autocorrectionDisabled()
                }

                Section("Business") {
                    TextField("Business name", text: $model.profile.businessName)
                    TextField("Sender name", text: $model.profile.senderName)
                    TextField("Sender email", text: $model.profile.senderEmail)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .autocorrectionDisabled()
                }

                Section("Invoice Defaults") {
                    Stepper("Due in \(model.profile.defaultDueDays) days", value: $model.profile.defaultDueDays, in: 0...30)
                    TextEditor(text: $model.profile.paymentInstructions)
                        .frame(minHeight: 96)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}
