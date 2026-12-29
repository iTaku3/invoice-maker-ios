import SwiftUI
import UIKit

struct InvoiceFormView: View {
    @EnvironmentObject private var store: InvoiceStore
    @State private var saveAsTemplate = false
    @State private var templateName = ""
    @State private var showingMissingAlert = false
    @State private var showingFolderPicker = false
    @State private var message: String?
    @State private var existingFileName: String?

    var body: some View {
        Form {
            templateSection
            recipientSection
            issuerSection
            paymentSection
            itemsSection
            optionsSection
            createSection
        }
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("請求書を作成")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("クリア", systemImage: "arrow.counterclockwise") { store.resetDraft() }
            }
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("完了") { dismissKeyboard() }
                    .fontWeight(.semibold)
            }
        }
        .fileImporter(isPresented: $showingFolderPicker, allowedContentTypes: [.folder]) { result in
            if case .success(let url) = result {
                do { try store.setOutputFolder(url); create() }
                catch { message = error.localizedDescription }
            }
        }
        .alert("未入力の項目があります", isPresented: $showingMissingAlert) {
            Button("戻って入力", role: .cancel) {}
            Button("このまま作成") { prepareToCreate() }
        } message: {
            Text(store.draft.missingFields.joined(separator: "、"))
        }
        .alert("同じ名前の請求書があります", isPresented: Binding(get: { existingFileName != nil }, set: { if !$0 { existingFileName = nil } })) {
            Button("別の名前で保存") { create(ifExists: .keepBoth) }
            Button("上書き", role: .destructive) { create(ifExists: .overwrite) }
            Button("キャンセル", role: .cancel) {}
        } message: {
            Text("\(existingFileName ?? "")\n上書きすると、元の請求書は元に戻せません。")
        }
        .alert("お知らせ", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
            Button("OK") { message = nil }
        } message: { Text(message ?? "") }
    }

    private var templateSection: some View {
        Section("テンプレート") {
            if store.templates.isEmpty {
                Label("保存済みテンプレートはありません", systemImage: "tray")
                    .foregroundStyle(.secondary)
            } else {
                Picker("読み込む", selection: Binding<UUID?>(get: { nil }, set: { id in
                    if let template = store.templates.first(where: { $0.id == id }) { store.loadTemplate(template) }
                })) {
                    Text("選択してください").tag(UUID?.none)
                    ForEach(store.templates) { Text($0.name).tag(Optional($0.id)) }
                }
            }
        }
    }

    private var recipientSection: some View {
        Section("請求情報") {
            TextField("請求先名（例：株式会社〇〇）", text: $store.draft.recipientName)
            DatePicker("発行日", selection: issueDateBinding, displayedComponents: .date)
            DatePicker("お支払い期日", selection: paymentDueDateBinding, displayedComponents: .date)
            Text("初期値は発行日の1か月後です。")
                .font(.caption)
                .foregroundStyle(.secondary)
            TextField("請求内容・件名", text: $store.draft.subject)
            TextField("備考（任意）", text: $store.draft.notes, axis: .vertical).lineLimit(2...4)
        }
    }

    private var issuerSection: some View {
        Section("請求元") {
            TextField("名前（請求元名）", text: $store.draft.issuerName)
            TextField("MAIL", text: $store.draft.email).keyboardType(.emailAddress).textInputAutocapitalization(.never)
            TextField("TEL", text: $store.draft.telephone).keyboardType(.phonePad)
        }
    }

    private var paymentSection: some View {
        Section("振込先") {
            TextField("金融機関名", text: $store.draft.bankName)
            TextField("金融機関コード", text: $store.draft.bankCode).keyboardType(.numberPad)
            TextField("店名", text: $store.draft.branchName)
            TextField("店番", text: $store.draft.branchCode).keyboardType(.numberPad)
            Picker("預金種目", selection: $store.draft.accountType) {
                ForEach(["普通", "当座", "貯蓄"], id: \.self) { Text($0) }
            }
            TextField("口座番号", text: $store.draft.accountNumber).keyboardType(.numberPad)
            TextField("口座名義", text: $store.draft.accountHolder)
        }
    }

    private var itemsSection: some View {
        Section("明細") {
            ForEach($store.draft.items) { $item in
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        TextField("内容", text: $item.description)
                        if store.draft.items.count > 1 {
                            Button(role: .destructive) { store.draft.items.removeAll { $0.id == item.id } } label: {
                                Image(systemName: "trash")
                            }.buttonStyle(.borderless)
                        }
                    }
                    HStack {
                        TextField("単価", value: $item.unitPrice, format: .number)
                            .keyboardType(.numberPad)
                        Stepper("数量 \(item.quantity)", value: $item.quantity, in: 1...999)
                    }
                    Text("金額  ¥\(item.amount.formatted())").font(.subheadline.weight(.semibold)).frame(maxWidth: .infinity, alignment: .trailing)
                }.padding(.vertical, 4)
            }
            Button("明細を追加", systemImage: "plus.circle") { store.draft.items.append(InvoiceItem()) }
            HStack {
                Text("合計").font(.headline)
                Spacer()
                Text("¥\(store.draft.total.formatted())").font(.title3.bold()).foregroundStyle(.blue)
            }
        }
    }

    private var optionsSection: some View {
        Section {
            Toggle("入力内容をテンプレートとして保存", isOn: $saveAsTemplate)
            if saveAsTemplate { TextField("テンプレート名（任意）", text: $templateName) }
        }
    }

    private var createSection: some View {
        Section {
            Button { validate() } label: {
                Label("PDFを作成して保存", systemImage: "doc.badge.plus")
                    .frame(maxWidth: .infinity).font(.headline)
            }
            .buttonStyle(.borderedProminent)
            .listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
            Text(store.outputFolderName.map { "保存先: \($0) / 請求先名 / 日付.pdf" } ?? "保存時に保存先フォルダを選択します")
                .font(.caption).foregroundStyle(.secondary).frame(maxWidth: .infinity, alignment: .center)
        }
    }

    private func validate() {
        if !store.draft.missingFields.isEmpty { showingMissingAlert = true }
        else { prepareToCreate() }
    }

    private func prepareToCreate() {
        if store.outputFolderName == nil { showingFolderPicker = true }
        else { create() }
    }

    private func create(ifExists policy: InvoiceStore.ExistingFilePolicy = .fail) {
        do {
            let url = try store.createPDF(ifExists: policy)
            if saveAsTemplate { store.saveTemplate(named: templateName); saveAsTemplate = false; templateName = "" }
            message = "PDFを保存しました。\n\(url.deletingLastPathComponent().lastPathComponent)/\(url.lastPathComponent)"
        } catch InvoiceError.fileAlreadyExists(let name) {
            existingFileName = name
        } catch { message = error.localizedDescription }
    }

    private func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    private var issueDateBinding: Binding<Date> {
        Binding(
            get: { store.draft.date },
            set: { newDate in
                let previousDefault = InvoiceDraft.defaultPaymentDueDate(for: store.draft.date)
                let currentDueDate = store.draft.effectivePaymentDueDate
                let followsDefault = Calendar.current.isDate(currentDueDate, inSameDayAs: previousDefault)
                store.draft.date = newDate
                if followsDefault {
                    store.draft.paymentDueDate = InvoiceDraft.defaultPaymentDueDate(for: newDate)
                }
            }
        )
    }

    private var paymentDueDateBinding: Binding<Date> {
        Binding(
            get: { store.draft.effectivePaymentDueDate },
            set: { store.draft.paymentDueDate = $0 }
        )
    }
}
