import SwiftUI
import UIKit

struct SettingsView: View {
    @EnvironmentObject private var store: InvoiceStore
    @State private var showingFolderPicker = false
    @State private var errorMessage: String?
    @State private var templateToDelete: InvoiceTemplate?
    @State private var isKeyboardVisible = false

    var body: some View {
        Form {
            Section("PDFの保存先") {
                LabeledContent("選択中", value: store.outputFolderName ?? "未設定")
                Button("保存先フォルダを選択", systemImage: "folder.badge.plus") { showingFolderPicker = true }
            }
            Section("請求元の初期値") {
                TextField("名前", text: $store.defaultIssuerName)
                TextField("MAIL", text: $store.defaultEmail).keyboardType(.emailAddress).textInputAutocapitalization(.never)
                TextField("TEL", text: $store.defaultTelephone).keyboardType(.phonePad)
            }
            Section("振込先の初期値") {
                TextField("金融機関名", text: $store.defaultBankName)
                TextField("金融機関コード", text: $store.defaultBankCode).keyboardType(.numberPad)
                TextField("店名", text: $store.defaultBranchName)
                TextField("店番", text: $store.defaultBranchCode).keyboardType(.numberPad)
                Picker("預金種目", selection: $store.defaultAccountType) {
                    ForEach(["普通", "当座", "貯蓄"], id: \.self) { Text($0) }
                }
                TextField("口座番号", text: $store.defaultAccountNumber).keyboardType(.numberPad)
                TextField("口座名義", text: $store.defaultAccountHolder)
                Text("新しい請求書をクリアしたときに反映されます。").font(.caption).foregroundStyle(.secondary)
            }
            Section("テンプレート管理") {
                if store.templates.isEmpty {
                    Text("保存済みテンプレートはありません").foregroundStyle(.secondary)
                } else {
                    ForEach(store.templates) { template in
                        NavigationLink {
                            TemplateEditView(template: template)
                        } label: {
                            VStack(alignment: .leading) {
                                Text(template.name)
                                Text(template.createdAt.formatted(date: .abbreviated, time: .omitted)).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                        .swipeActions(edge: .trailing) {
                            Button("削除", systemImage: "trash", role: .destructive) {
                                templateToDelete = template
                            }
                        }
                    }
                }
            }
            Section("ファイル構成") {
                Text("選択したフォルダ / 請求先名 / yyyy-MM-dd.pdf")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            Section("このアプリについて") {
                NavigationLink("プライバシーポリシー") { PrivacyPolicyView() }
            }
        }
        .navigationTitle("設定")
        .scrollDismissesKeyboard(.interactively)
        .toolbar {
            // 数字キーボードには改行キーがない。.keyboard配置はこの画面の初回入力時に表示されないため、ナビゲーションバーに置く。
            if isKeyboardVisible {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完了") {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }.fontWeight(.semibold)
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in isKeyboardVisible = true }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in isKeyboardVisible = false }
        .fileImporter(isPresented: $showingFolderPicker, allowedContentTypes: [.folder]) { result in
            do { try store.setOutputFolder(try result.get()) }
            catch { errorMessage = error.localizedDescription }
        }
        .alert("保存先を設定できませんでした", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
            Button("OK") { errorMessage = nil }
        } message: { Text(errorMessage ?? "") }
        .confirmationDialog("テンプレートを削除しますか？", isPresented: Binding(get: { templateToDelete != nil }, set: { if !$0 { templateToDelete = nil } }), titleVisibility: .visible) {
            Button("削除", role: .destructive) {
                if let templateToDelete { store.deleteTemplate(templateToDelete) }
                templateToDelete = nil
            }
            Button("キャンセル", role: .cancel) { templateToDelete = nil }
        } message: {
            Text(templateToDelete?.name ?? "")
        }
    }
}
