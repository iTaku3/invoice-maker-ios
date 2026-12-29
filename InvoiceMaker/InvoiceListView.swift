import SwiftUI
import PDFKit

struct InvoiceListView: View {
    @EnvironmentObject private var store: InvoiceStore
    @State private var invoiceToDelete: SavedInvoice?
    @State private var errorMessage: String?

    var body: some View {
        Group {
            if store.outputFolderName == nil {
                ContentUnavailableView("保存先が未設定です", systemImage: "folder.badge.questionmark", description: Text("設定タブから保存先フォルダを選択してください。"))
            } else if store.invoices.isEmpty {
                ContentUnavailableView("請求書はまだありません", systemImage: "doc.text", description: Text("作成したPDFがここに表示されます。"))
            } else {
                List(store.invoices) { invoice in
                    NavigationLink {
                        PDFPreviewScreen(invoice: invoice)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(invoice.recipient).font(.headline)
                            Text(invoice.url.deletingPathExtension().lastPathComponent)
                            Text(invoice.modifiedAt.formatted(date: .abbreviated, time: .shortened)).font(.caption).foregroundStyle(.secondary)
                        }.padding(.vertical, 4)
                    }
                    .swipeActions(edge: .trailing) {
                        Button("削除", systemImage: "trash", role: .destructive) {
                            invoiceToDelete = invoice
                        }
                    }
                }.refreshable { store.refreshInvoices() }
            }
        }
        .navigationTitle("作成した請求書")
        .onAppear { store.refreshInvoices() }
        .alert("請求書を削除しますか？", isPresented: Binding(get: { invoiceToDelete != nil }, set: { if !$0 { invoiceToDelete = nil } })) {
            Button("キャンセル", role: .cancel) { invoiceToDelete = nil }
            Button("削除", role: .destructive) {
                guard let invoice = invoiceToDelete else { return }
                invoiceToDelete = nil
                do { try store.deleteInvoice(invoice) }
                catch { errorMessage = error.localizedDescription }
            }
        } message: {
            Text(invoiceToDelete.map { "\($0.recipient) / \($0.url.lastPathComponent)\nこの操作は取り消せません。" } ?? "")
        }
        .alert("削除できませんでした", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
            Button("OK") { errorMessage = nil }
        } message: {
            Text(errorMessage ?? "")
        }
    }
}

struct PDFPreviewScreen: View {
    @EnvironmentObject private var store: InvoiceStore
    let invoice: SavedInvoice
    @State private var data: Data?
    @State private var shareURL: URL?

    var body: some View {
        ZStack {
            if let data { PDFKitView(data: data) }
            else { ProgressView() }
        }
        .navigationTitle(invoice.url.lastPathComponent)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let shareURL {
                ShareLink(item: shareURL, preview: SharePreview(invoice.url.lastPathComponent, image: Image(systemName: "doc.richtext")))
            }
        }
        .onAppear {
            // タブを切り替えて戻ったときも、共有用ファイルを作り直す。
            if shareURL == nil { loadPDF() }
        }
        .onDisappear {
            if let shareURL { try? FileManager.default.removeItem(at: shareURL.deletingLastPathComponent()) }
            shareURL = nil
        }
    }

    private func loadPDF() {
        guard let loaded = store.data(for: invoice.url) else { return }
        data = loaded
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let url = directory.appendingPathComponent(invoice.url.lastPathComponent)
        if (try? loaded.write(to: url, options: .atomic)) != nil { shareURL = url }
    }
}

private struct PDFKitView: UIViewRepresentable {
    let data: Data
    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.displayMode = .singlePageContinuous
        view.document = PDFDocument(data: data)
        return view
    }
    func updateUIView(_ uiView: PDFView, context: Context) {}
}
