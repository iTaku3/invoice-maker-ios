import UIKit

enum InvoicePDFRenderer {
    private static let page = CGRect(x: 0, y: 0, width: 595.2, height: 841.8)
    private static let accent = UIColor(red: 0.08, green: 0.39, blue: 0.92, alpha: 1)
    private static let ink = UIColor(red: 0.10, green: 0.13, blue: 0.18, alpha: 1)
    private static let secondaryInk = UIColor(red: 0.36, green: 0.40, blue: 0.47, alpha: 1)
    private static let paleBlue = UIColor(red: 0.94, green: 0.97, blue: 1.00, alpha: 1)
    private static let rule = UIColor(red: 0.84, green: 0.87, blue: 0.91, alpha: 1)

    static func render(_ draft: InvoiceDraft) throws -> Data {
        let firstItems = Array(draft.items.prefix(8))
        let remainingItems = Array(draft.items.dropFirst(8))
        let continuationPages = stride(from: 0, to: remainingItems.count, by: 16).map {
            Array(remainingItems[$0..<min($0 + 16, remainingItems.count)])
        }
        let totalPages = 1 + continuationPages.count
        let renderer = UIGraphicsPDFRenderer(bounds: page)

        return renderer.pdfData { context in
            context.beginPage()
            drawPageBackground(context.cgContext)
            drawFirstPage(draft, items: firstItems, context: context.cgContext)
            if totalPages == 1 {
                drawClosingSection(draft, context: context.cgContext)
            }
            drawFooter(pageNumber: 1, totalPages: totalPages)

            for (index, items) in continuationPages.enumerated() {
                context.beginPage()
                drawPageBackground(context.cgContext)
                drawContinuationPage(draft, items: items, context: context.cgContext)
                if index == continuationPages.count - 1 {
                    drawClosingSection(draft, context: context.cgContext)
                }
                drawFooter(pageNumber: index + 2, totalPages: totalPages)
            }
        }
    }

    private static func drawPageBackground(_ cg: CGContext) {
        UIColor.white.setFill()
        cg.fill(page)
        accent.setFill()
        cg.fill(CGRect(x: 0, y: 0, width: page.width, height: 9))
    }

    private static func drawFirstPage(_ draft: InvoiceDraft, items: [InvoiceItem], context cg: CGContext) {
        draw("請求書", at: CGRect(x: 44, y: 42, width: 210, height: 42), font: .systemFont(ofSize: 30, weight: .bold), color: ink)

        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "ja_JP")
        dateFormatter.dateFormat = "yyyy年M月d日"
        draw("発行日", at: CGRect(x: 390, y: 47, width: 55, height: 16), font: .systemFont(ofSize: 9, weight: .medium), color: secondaryInk, alignment: .right)
        draw(dateFormatter.string(from: draft.date), at: CGRect(x: 452, y: 45, width: 99, height: 19), font: .systemFont(ofSize: 11, weight: .semibold), color: ink, alignment: .right)

        draw("ご請求先", at: CGRect(x: 44, y: 104, width: 240, height: 17), font: .systemFont(ofSize: 9, weight: .semibold), color: accent)
        drawFitting("\(draft.recipientName) 御中", at: CGRect(x: 44, y: 124, width: 265, height: 30), expandingTo: CGRect(x: 44, y: 124, width: 265, height: 62), size: 19, weight: .semibold, color: ink)

        fillRoundedRect(CGRect(x: 329, y: 89, width: 222, height: 96), radius: 11, color: paleBlue)
        draw("請求元", at: CGRect(x: 344, y: 103, width: 192, height: 15), font: .systemFont(ofSize: 9, weight: .semibold), color: accent)
        drawFitting(draft.issuerName, at: CGRect(x: 344, y: 121, width: 192, height: 21), expandingTo: CGRect(x: 344, y: 118, width: 192, height: 28), size: 14, weight: .bold, color: ink)
        drawFitting("MAIL  \(draft.email)", at: CGRect(x: 344, y: 147, width: 192, height: 15), size: 8.5, color: secondaryInk)
        drawFitting("TEL    \(draft.telephone)", at: CGRect(x: 344, y: 165, width: 192, height: 15), size: 8.5, color: secondaryInk)

        cg.setStrokeColor(rule.cgColor)
        cg.setLineWidth(0.7)
        cg.move(to: CGPoint(x: 44, y: 199)); cg.addLine(to: CGPoint(x: 551, y: 199)); cg.strokePath()

        draw("件名", at: CGRect(x: 44, y: 218, width: 42, height: 16), font: .systemFont(ofSize: 9, weight: .semibold), color: secondaryInk)
        drawFitting(draft.subject, at: CGRect(x: 44, y: 239, width: 507, height: 25), expandingTo: CGRect(x: 44, y: 236, width: 507, height: 44), size: 15, weight: .semibold, color: ink)

        let tableBottom = drawTable(items: items, top: 286, rowCount: 8, context: cg)
        fillRoundedRect(CGRect(x: 352, y: tableBottom + 10, width: 199, height: 55), radius: 11, color: accent)
        draw("ご請求金額", at: CGRect(x: 367, y: tableBottom + 21, width: 80, height: 14), font: .systemFont(ofSize: 9, weight: .medium), color: .white)
        drawFitting(currency(draft.total), at: CGRect(x: 367, y: tableBottom + 34, width: 169, height: 24), size: 17, weight: .bold, color: .white, alignment: .right)
    }

    private static func drawClosingSection(_ draft: InvoiceDraft, context cg: CGContext) {
        if !draft.notes.trimmed.isEmpty {
            draw("備考", at: CGRect(x: 44, y: 622, width: 44, height: 15), font: .systemFont(ofSize: 9, weight: .semibold), color: secondaryInk)
            drawNotes(draft.notes, at: CGRect(x: 95, y: 620, width: 456, height: 57))
        }

        let paymentTop: CGFloat = 681
        cg.setStrokeColor(rule.cgColor)
        cg.setLineWidth(0.7)
        cg.move(to: CGPoint(x: 44, y: paymentTop))
        cg.addLine(to: CGPoint(x: 551, y: paymentTop))
        cg.strokePath()

        accent.setFill()
        cg.fill(CGRect(x: 44, y: paymentTop + 12, width: 3, height: 88))
        draw("振込先", at: CGRect(x: 56, y: paymentTop + 13, width: 58, height: 16), font: .systemFont(ofSize: 9, weight: .semibold), color: accent)
        let paymentRows = [
            ("金融機関名", "\(draft.bankName)（\(draft.bankCode)）"),
            ("店名", "\(draft.branchName)（\(draft.branchCode)）"),
            ("預金種目", draft.accountType),
            ("口座番号", draft.accountNumber),
            ("口座名義", draft.accountHolder),
            ("お支払期限", paymentDeadlineText(for: draft.effectivePaymentDueDate))
        ]
        for (index, row) in paymentRows.enumerated() {
            let y = paymentTop + 11 + CGFloat(index) * 15
            draw(row.0, at: CGRect(x: 127, y: y, width: 91, height: 14), font: .systemFont(ofSize: 8.5, weight: .medium), color: secondaryInk)
            drawFitting(row.1, at: CGRect(x: 225, y: y, width: 326, height: 14), size: index == paymentRows.count - 1 ? 8.5 : 9.3, weight: .medium, color: ink)
        }
    }

    private static func drawContinuationPage(_ draft: InvoiceDraft, items: [InvoiceItem], context cg: CGContext) {
        draw("請求書", at: CGRect(x: 44, y: 42, width: 180, height: 34), font: .systemFont(ofSize: 23, weight: .bold), color: ink)
        draw("明細 続き", at: CGRect(x: 44, y: 82, width: 100, height: 18), font: .systemFont(ofSize: 10, weight: .semibold), color: accent)
        drawFitting("\(draft.recipientName) 御中", at: CGRect(x: 250, y: 49, width: 301, height: 22), expandingTo: CGRect(x: 250, y: 46, width: 301, height: 32), size: 12, weight: .semibold, color: ink, alignment: .right)
        _ = drawTable(items: items, top: 119, rowCount: max(items.count, 8), context: cg)
    }

    @discardableResult
    private static func drawTable(items: [InvoiceItem], top: CGFloat, rowCount: Int, context cg: CGContext) -> CGFloat {
        let left: CGFloat = 44
        let right: CGFloat = 551
        let columns: [CGFloat] = [left, 330, 402, 446, right]
        let headerHeight: CGFloat = 27
        let rowHeight: CGFloat = 28
        let bottom = top + headerHeight + CGFloat(rowCount) * rowHeight

        UIColor(red: 0.965, green: 0.975, blue: 0.99, alpha: 1).setFill()
        cg.fill(CGRect(x: left, y: top, width: right - left, height: headerHeight))
        draw("内容", at: CGRect(x: 53, y: top + 7, width: 260, height: 15), font: .systemFont(ofSize: 9, weight: .semibold), color: secondaryInk)
        draw("単価", at: CGRect(x: 338, y: top + 7, width: 56, height: 15), font: .systemFont(ofSize: 9, weight: .semibold), color: secondaryInk)
        draw("数量", at: CGRect(x: 410, y: top + 7, width: 32, height: 15), font: .systemFont(ofSize: 9, weight: .semibold), color: secondaryInk)
        draw("金額", at: CGRect(x: 454, y: top + 7, width: 88, height: 15), font: .systemFont(ofSize: 9, weight: .semibold), color: secondaryInk)

        cg.setStrokeColor(rule.cgColor)
        cg.setLineWidth(0.55)
        cg.move(to: CGPoint(x: left, y: top)); cg.addLine(to: CGPoint(x: right, y: top))
        for row in 0...rowCount {
            let y = top + headerHeight + CGFloat(row) * rowHeight
            cg.move(to: CGPoint(x: left, y: y)); cg.addLine(to: CGPoint(x: right, y: y))
        }
        for x in columns.dropFirst().dropLast() {
            cg.move(to: CGPoint(x: x, y: top)); cg.addLine(to: CGPoint(x: x, y: bottom))
        }
        cg.strokePath()

        for (index, item) in items.prefix(rowCount).enumerated() {
            let y = top + headerHeight + 7 + CGFloat(index) * rowHeight
            drawFitting(item.description, at: CGRect(x: 53, y: y, width: 268, height: 16), expandingTo: CGRect(x: 53, y: y - 6, width: 268, height: 26), size: 9, color: ink)
            drawFitting(currency(item.unitPrice), at: CGRect(x: 335, y: y, width: 61, height: 16), size: 9, color: ink, alignment: .right)
            draw("\(item.quantity)", at: CGRect(x: 407, y: y, width: 34, height: 16), font: .systemFont(ofSize: 9), color: ink, alignment: .center)
            drawFitting(currency(item.amount), at: CGRect(x: 451, y: y, width: 94, height: 16), size: 9, weight: .medium, color: ink, alignment: .right)
        }
        return bottom
    }

    private static func drawFooter(pageNumber: Int, totalPages: Int) {
        draw("\(pageNumber) / \(totalPages)", at: CGRect(x: 480, y: 811, width: 71, height: 14), font: .systemFont(ofSize: 8, weight: .medium), color: secondaryInk, alignment: .right)
    }

    private static func paymentDeadlineText(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.dateFormat = "yyyy年M月d日"
        return "\(formatter.string(from: date))までに上記金額をお支払いお願いいたします。"
    }

    private static func fillRoundedRect(_ rect: CGRect, radius: CGFloat, color: UIColor) {
        color.setFill()
        UIBezierPath(roundedRect: rect, cornerRadius: radius).fill()
    }

    private static func currency(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return "¥ \(formatter.string(from: value as NSNumber) ?? "0")"
    }

    /// 1行で収まる場合は `rect` にそのまま描画する。収まらない場合は `area`（省略時は `rect`）の中で
    /// 折り返しながら文字を縮小し、最小サイズでも収まらないときだけ末尾を「…」で省略する。
    private static func drawFitting(_ text: String, at rect: CGRect, expandingTo area: CGRect? = nil, size: CGFloat, weight: UIFont.Weight = .regular, color: UIColor, alignment: NSTextAlignment = .left) {
        let font = UIFont.systemFont(ofSize: size, weight: weight)
        let singleLine = text.components(separatedBy: .newlines).joined(separator: " ")
        if (singleLine as NSString).size(withAttributes: [.font: font]).width <= rect.width {
            draw(singleLine, at: rect, font: font, color: color, alignment: alignment)
            return
        }
        let area = area ?? rect
        drawShrinking(singleLine, in: area, size: size, minimumSize: 5, weight: weight, color: color, alignment: alignment, centered: true)
    }

    private static func drawNotes(_ text: String, at rect: CGRect) {
        drawShrinking(text, in: rect, size: 9, minimumSize: 5, weight: .regular, color: ink, alignment: .left, centered: false, lineHeightRatio: 14.0 / 9.0)
    }

    private static func drawShrinking(_ text: String, in area: CGRect, size: CGFloat, minimumSize: CGFloat, weight: UIFont.Weight, color: UIColor, alignment: NSTextAlignment, centered: Bool, lineHeightRatio: CGFloat? = nil) {
        let bounds = CGSize(width: area.width, height: .greatestFiniteMagnitude)
        var fontSize = size
        while true {
            let style = NSMutableParagraphStyle()
            style.alignment = alignment
            if let lineHeightRatio {
                style.minimumLineHeight = fontSize * lineHeightRatio
                style.maximumLineHeight = fontSize * lineHeightRatio
            }
            let string = NSAttributedString(string: text, attributes: [
                .font: UIFont.systemFont(ofSize: fontSize, weight: weight), .foregroundColor: color, .paragraphStyle: style
            ])
            let height = ceil(string.boundingRect(with: bounds, options: .usesLineFragmentOrigin, context: nil).height)
            if height <= area.height || fontSize <= minimumSize {
                let offset = centered ? max(0, (area.height - height) / 2) : 0
                string.draw(with: CGRect(x: area.minX, y: area.minY + offset, width: area.width, height: area.height - offset),
                            options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine], context: nil)
                return
            }
            fontSize = max(minimumSize, fontSize - 0.5)
        }
    }

    private static func draw(_ text: String, at rect: CGRect, font: UIFont, color: UIColor, alignment: NSTextAlignment = .left) {
        let style = NSMutableParagraphStyle()
        style.alignment = alignment
        (text as NSString).draw(in: rect, withAttributes: [.font: font, .foregroundColor: color, .paragraphStyle: style])
    }
}
