import Foundation

struct InvoiceItem: Identifiable, Codable, Hashable {
    var id = UUID()
    var description = ""
    var unitPrice: Int = 0 {
        didSet { unitPrice = Self.clampedPrice(unitPrice) }
    }
    var quantity: Int = 1
    var amount: Int { Self.clampedPrice(unitPrice) * quantity }

    /// 桁あふれによるクラッシュを防ぐための単価の上限。
    static let maxUnitPrice = 999_999_999

    private static func clampedPrice(_ value: Int) -> Int {
        min(max(value, -maxUnitPrice), maxUnitPrice)
    }
}

struct InvoiceDraft: Codable, Hashable {
    var recipientName = ""
    var issuerName = ""
    var email = ""
    var telephone = ""
    var date = Date()
    var paymentDueDate: Date? = Calendar.current.date(byAdding: .month, value: 1, to: Date())
    var subject = ""
    var bankName = ""
    var bankCode = ""
    var branchName = ""
    var branchCode = ""
    var accountType = "普通"
    var accountNumber = ""
    var accountHolder = ""
    var notes = ""
    var items = [InvoiceItem()]

    var total: Int { items.reduce(0) { $0 + $1.amount } }

    var effectivePaymentDueDate: Date {
        paymentDueDate ?? Self.defaultPaymentDueDate(for: date)
    }

    static func defaultPaymentDueDate(for issueDate: Date) -> Date {
        Calendar.current.date(byAdding: .month, value: 1, to: issueDate) ?? issueDate
    }

    var missingFields: [String] {
        var missing: [String] = []
        if recipientName.trimmed.isEmpty { missing.append("請求先名") }
        if issuerName.trimmed.isEmpty { missing.append("請求元名") }
        if email.trimmed.isEmpty { missing.append("MAIL") }
        if telephone.trimmed.isEmpty { missing.append("TEL") }
        if subject.trimmed.isEmpty { missing.append("請求内容") }
        if bankName.trimmed.isEmpty { missing.append("金融機関名") }
        if branchName.trimmed.isEmpty { missing.append("店名") }
        if accountNumber.trimmed.isEmpty { missing.append("口座番号") }
        if items.filter({ !$0.description.trimmed.isEmpty && $0.unitPrice > 0 && $0.quantity > 0 }).isEmpty {
            missing.append("明細")
        }
        return missing
    }
}

struct InvoiceTemplate: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var draft: InvoiceDraft
    var createdAt = Date()
}

struct SavedInvoice: Identifiable, Hashable {
    var id: URL { url }
    let url: URL
    let recipient: String
    let modifiedAt: Date
}

extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }

    var safeFileName: String {
        let invalid = CharacterSet(charactersIn: "/\\:?%*|\"<>\n\r")
        let value = components(separatedBy: invalid).joined(separator: "_").trimmed
        return value.isEmpty ? "名称未設定" : value
    }
}
