import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            NavigationStack { InvoiceFormView() }
                .tabItem { Label("作成", systemImage: "square.and.pencil") }
            NavigationStack { InvoiceListView() }
                .tabItem { Label("閲覧", systemImage: "doc.text.magnifyingglass") }
            NavigationStack { SettingsView() }
                .tabItem { Label("設定", systemImage: "gearshape") }
        }
    }
}

