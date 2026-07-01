import SwiftUI

@main
struct FieldInvoiceAssistantApp: App {
    @State private var appModel = AppModel()

    var body: some Scene {
        WindowGroup {
            AIModeView()
                .environment(appModel)
        }
    }
}
