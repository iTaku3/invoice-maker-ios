import Foundation
import SwiftUI

@MainActor
final class InvoiceStore: ObservableObject {
    @Published var draft = InvoiceDraft()
    @Published private(set) var templates: [InvoiceTemplate] = []
    @Published private(set) var invoices: [SavedInvoice] = []
    @Published private(set) var outputFolderName: String?

    @AppStorage("issuerName") var defaultIssuerName = ""
    @AppStorage("issuerEmail") var defaultEmail = ""
    @AppStorage("issuerTelephone") var defaultTelephone = ""
    @AppStorage("bankName") var defaultBankName = ""
    @AppStorage("bankCode") var defaultBankCode = ""
    @AppStorage("branchName") var defaultBranchName = ""
    @AppStorage("branchCode") var defaultBranchCode = ""
    @AppStorage("accountType") var defaultAccountType = "普通"
    @AppStorage("accountNumber") var defaultAccountNumber = ""
    @AppStorage("accountHolder") var defaultAccountHolder = ""

    private let templatesKey = "invoiceTemplates"
    private let bookmarkKey = "outputFolderBookmark"

    init() {
        loadTemplates()
        refreshFolderName()
        applyDefaults(to: &draft)
    }

    func resetDraft() {
        draft = InvoiceDraft()
        applyDefaults(to: &draft)
    }

    func loadTemplate(_ template: InvoiceTemplate) {
        draft = template.draft
        draft.date = Date()
        draft.paymentDueDate = InvoiceDraft.defaultPaymentDueDate(for: draft.date)
    }

    func saveTemplate(named name: String) {
        let finalName = name.trimmed.isEmpty ? (draft.subject.trimmed.isEmpty ? "テンプレート" : draft.subject.trimmed) : name.trimmed
        templates.insert(InvoiceTemplate(name: finalName, draft: draft), at: 0)
        persistTemplates()
    }

    func deleteTemplates(at offsets: IndexSet) {
        templates.remove(atOffsets: offsets)
        persistTemplates()
    }

    func updateTemplate(id: UUID, name: String, draft: InvoiceDraft) {
        guard let index = templates.firstIndex(where: { $0.id == id }) else { return }
        templates[index].name = name.trimmed.isEmpty ? "テンプレート" : name.trimmed
        templates[index].draft = draft
        persistTemplates()
    }

    func deleteTemplate(_ template: InvoiceTemplate) {
        templates.removeAll { $0.id == template.id }
        persistTemplates()
    }

    func setOutputFolder(_ url: URL) throws {
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }

        let data = try url.bookmarkData(options: .minimalBookmark, includingResourceValuesForKeys: nil, relativeTo: nil)
        UserDefaults.standard.set(data, forKey: bookmarkKey)
        outputFolderName = url.lastPathComponent
        refreshInvoices()
    }

    enum ExistingFilePolicy {
        case fail, overwrite, keepBoth
    }

    @discardableResult
    func createPDF(ifExists policy: ExistingFilePolicy = .fail) throws -> URL {
        guard let root = resolvedOutputFolder() else { throw InvoiceError.outputFolderNotSelected }
        let access = root.startAccessingSecurityScopedResource()
        defer { if access { root.stopAccessingSecurityScopedResource() } }

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.dateFormat = "yyyy-MM-dd"
        let data = try InvoicePDFRenderer.render(draft)
        var coordinationError: NSError?
        var writeResult: Result<URL, Error>?

        NSFileCoordinator().coordinate(writingItemAt: root, options: .forMerging, error: &coordinationError) { coordinatedRoot in
            do {
                let recipientFolder = coordinatedRoot.appendingPathComponent(draft.recipientName.safeFileName, isDirectory: true)
                try FileManager.default.createDirectory(at: recipientFolder, withIntermediateDirectories: true)
                let baseName = formatter.string(from: draft.date)
                var output = recipientFolder.appendingPathComponent("\(baseName).pdf")
                if FileManager.default.fileExists(atPath: output.path) {
                    switch policy {
                    case .fail:
                        throw InvoiceError.fileAlreadyExists("\(recipientFolder.lastPathComponent)/\(output.lastPathComponent)")
                    case .overwrite:
                        break
                    case .keepBoth:
                        var number = 2
                        repeat {
                            output = recipientFolder.appendingPathComponent("\(baseName)-\(number).pdf")
                            number += 1
                        } while FileManager.default.fileExists(atPath: output.path)
                    }
                }
                try data.write(to: output, options: .atomic)
                writeResult = .success(output)
            } catch {
                writeResult = .failure(error)
            }
        }

        if let coordinationError { throw coordinationError }
        guard let writeResult else { throw InvoiceError.fileProviderDidNotRespond }
        let output = try writeResult.get()
        refreshInvoices()
        return output
    }

    func refreshInvoices() {
        guard let root = resolvedOutputFolder() else {
            invoices = []
            return
        }
        let access = root.startAccessingSecurityScopedResource()
        defer { if access { root.stopAccessingSecurityScopedResource() } }
        let keys: Set<URLResourceKey> = [.isRegularFileKey, .contentModificationDateKey]
        var coordinationError: NSError?
        var found: [SavedInvoice] = []
        NSFileCoordinator().coordinate(readingItemAt: root, options: [], error: &coordinationError) { coordinatedRoot in
            let urls = FileManager.default.enumerator(at: coordinatedRoot, includingPropertiesForKeys: Array(keys))?
                .compactMap { $0 as? URL }
                .filter { $0.pathExtension.lowercased() == "pdf" } ?? []
            found = urls.compactMap { url in
                let values = try? url.resourceValues(forKeys: keys)
                return SavedInvoice(url: url, recipient: url.deletingLastPathComponent().lastPathComponent,
                                    modifiedAt: values?.contentModificationDate ?? .distantPast)
            }
        }
        invoices = coordinationError == nil ? found.sorted { $0.modifiedAt > $1.modifiedAt } : []
    }

    func data(for url: URL) -> Data? {
        guard let root = resolvedOutputFolder() else { return nil }
        let access = root.startAccessingSecurityScopedResource()
        defer { if access { root.stopAccessingSecurityScopedResource() } }
        var coordinationError: NSError?
        var data: Data?
        NSFileCoordinator().coordinate(readingItemAt: url, options: [], error: &coordinationError) { coordinatedURL in
            data = try? Data(contentsOf: coordinatedURL)
        }
        return coordinationError == nil ? data : nil
    }

    func deleteInvoice(_ invoice: SavedInvoice) throws {
        guard let root = resolvedOutputFolder() else { throw InvoiceError.outputFolderNotSelected }
        let access = root.startAccessingSecurityScopedResource()
        defer { if access { root.stopAccessingSecurityScopedResource() } }

        var coordinationError: NSError?
        var deletionError: Error?
        NSFileCoordinator().coordinate(writingItemAt: invoice.url, options: .forDeleting, error: &coordinationError) { coordinatedURL in
            do {
                let recipientFolder = coordinatedURL.deletingLastPathComponent()
                try FileManager.default.removeItem(at: coordinatedURL)
                let remaining = try FileManager.default.contentsOfDirectory(at: recipientFolder, includingPropertiesForKeys: nil)
                if remaining.isEmpty {
                    try FileManager.default.removeItem(at: recipientFolder)
                }
            } catch {
                deletionError = error
            }
        }

        if let coordinationError { throw coordinationError }
        if let deletionError { throw deletionError }
        refreshInvoices()
    }

    private func applyDefaults(to draft: inout InvoiceDraft) {
        draft.issuerName = defaultIssuerName
        draft.email = defaultEmail
        draft.telephone = defaultTelephone
        draft.bankName = defaultBankName
        draft.bankCode = defaultBankCode
        draft.branchName = defaultBranchName
        draft.branchCode = defaultBranchCode
        draft.accountType = defaultAccountType
        draft.accountNumber = defaultAccountNumber
        draft.accountHolder = defaultAccountHolder
    }

    private func loadTemplates() {
        guard let data = UserDefaults.standard.data(forKey: templatesKey) else { return }
        templates = (try? JSONDecoder().decode([InvoiceTemplate].self, from: data)) ?? []
    }

    private func persistTemplates() {
        if let data = try? JSONEncoder().encode(templates) {
            UserDefaults.standard.set(data, forKey: templatesKey)
        }
    }

    private func refreshFolderName() {
        outputFolderName = resolvedOutputFolder()?.lastPathComponent
        refreshInvoices()
    }

    private func resolvedOutputFolder() -> URL? {
        guard let data = UserDefaults.standard.data(forKey: bookmarkKey) else { return nil }
        var stale = false
        guard let url = try? URL(resolvingBookmarkData: data, options: [.withoutUI], relativeTo: nil, bookmarkDataIsStale: &stale) else { return nil }
        if stale {
            let access = url.startAccessingSecurityScopedResource()
            defer { if access { url.stopAccessingSecurityScopedResource() } }
            if let refreshed = try? url.bookmarkData(options: .minimalBookmark, includingResourceValuesForKeys: nil, relativeTo: nil) {
                UserDefaults.standard.set(refreshed, forKey: bookmarkKey)
            }
        }
        return url
    }
}

enum InvoiceError: LocalizedError {
    case outputFolderNotSelected
    case fileProviderDidNotRespond
    case fileAlreadyExists(String)

    var errorDescription: String? {
        switch self {
        case .outputFolderNotSelected:
            return "保存先フォルダを設定してください。"
        case .fileProviderDidNotRespond:
            return "保存先のファイルサービスが応答しませんでした。保存先を選び直してください。"
        case .fileAlreadyExists(let name):
            return "\(name) はすでに存在します。"
        }
    }
}
