import SwiftUI
import UIKit

struct TemplateEditView: View {
    @EnvironmentObject private var store: InvoiceStore
    @Environment(\.dismiss) private var dismiss
    let template: InvoiceTemplate
    @State private var name: String
    @State private var draft: InvoiceDraft
    @State private var showingSaved = false

    init(template: InvoiceTemplate) {
        self.template = template
        _name = State(initialValue: template.name)
        _draft = State(initialValue: template.draft)
    }

    var body: some View {
        Form {
            Section("テンプレート") {
                TextField("テンプレート名", text: $name)
            }

            Section("請求情報") {
                TextField("請求先名", text: $draft.recipientName)
                TextField("請求内容・件名", text: $draft.subject)
                TextField("備考（任意）", text: $draft.notes, axis: .vertical).lineLimit(2...4)
            }

            Section("請求元") {
                TextField("名前（請求元名）", text: $draft.issuerName)
                TextField("MAIL", text: $draft.email).keyboardType(.emailAddress).textInputAutocapitalization(.never)
                TextField("TEL", text: $draft.telephone).keyboardType(.phonePad)
            }

            Section("振込先") {
                TextField("金融機関名", text: $draft.bankName)
                TextField("金融機関コード", text: $draft.bankCode).keyboardType(.numberPad)
                TextField("店名", text: $draft.branchName)
                TextField("店番", text: $draft.branchCode).keyboardType(.numberPad)
                Picker("預金種目", selection: $draft.accountType) {
                    ForEach(["普通", "当座", "貯蓄"], id: \.self) { Text($0) }
                }
                TextField("口座番号", text: $draft.accountNumber).keyboardType(.numberPad)
                TextField("口座名義", text: $draft.accountHolder)
            }

            Section("明細") {
                ForEach($draft.items) { $item in
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            TextField("内容", text: $item.description)
                            if draft.items.count > 1 {
                                Button(role: .destructive) { draft.items.removeAll { $0.id == item.id } } label: {
                                    Image(systemName: "trash")
                                }.buttonStyle(.borderless)
                            }
                        }
                        HStack {
                            TextField("単価", value: $item.unitPrice, format: .number).keyboardType(.numberPad)
                            Stepper("数量 \(item.quantity)", value: $item.quantity, in: 1...999)
                        }
                        Text("金額  ¥\(item.amount.formatted())")
                            .font(.subheadline.weight(.semibold)).frame(maxWidth: .infinity, alignment: .trailing)
                    }.padding(.vertical, 4)
                }
                Button("明細を追加", systemImage: "plus.circle") { draft.items.append(InvoiceItem()) }
            }

            Section {
                Button {
                    store.updateTemplate(id: template.id, name: name, draft: draft)
                    showingSaved = true
                } label: {
                    Label("変更を保存", systemImage: "checkmark.circle.fill")
                        .frame(maxWidth: .infinity).font(.headline)
                }
                .buttonStyle(.borderedProminent)
                .listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
            }
        }
        .navigationTitle("テンプレートを編集")
        .navigationBarTitleDisplayMode(.inline)
        .scrollDismissesKeyboard(.interactively)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("完了") {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }.fontWeight(.semibold)
            }
        }
        .alert("保存しました", isPresented: $showingSaved) {
            Button("OK") { dismiss() }
        } message: {
            Text("テンプレートの内容を更新しました。")
        }
    }
}
