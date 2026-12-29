import SwiftUI

@main
struct InvoiceMakerApp: App {
    @StateObject private var store = InvoiceStore()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(store)
                .tint(.blue)
        }
    }
}
