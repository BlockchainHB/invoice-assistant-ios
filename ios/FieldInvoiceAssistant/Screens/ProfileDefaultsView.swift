import SwiftUI

struct ProfileDefaultsView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var profile: ProfileDefaults

    var body: some View {
        NavigationStack {
            Form {
                Section("Business") {
                    TextField("Business name", text: $profile.businessName)
                    TextField("Sender name", text: $profile.senderName)
                    TextField("Sender email", text: $profile.senderEmail)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                }

                Section("Defaults") {
                    Stepper("Due in \(profile.defaultDueDays) days", value: $profile.defaultDueDays, in: 0...30)
                    TextEditor(text: $profile.paymentInstructions)
                        .frame(minHeight: 96)
                }
            }
            .navigationTitle("Profile Defaults")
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
