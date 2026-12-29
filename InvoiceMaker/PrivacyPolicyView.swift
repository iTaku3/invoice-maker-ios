import SwiftUI

struct PrivacyPolicyView: View {
    private let sections: [(title: String, body: String)] = [
        ("収集する情報", "本アプリは、利用者の情報を開発者や第三者のサーバーへ送信しません。広告、アクセス解析、トラッキングも行いません。"),
        ("端末に保存する情報", "請求元の情報、振込先の情報、テンプレート、保存先フォルダの設定は、この端末のアプリ内に保存され、入力の補助と請求書の作成にのみ使用します。端末のバックアップを有効にしている場合は、バックアップに含まれることがあります。"),
        ("作成したPDF", "請求書のPDFは、利用者が選択したフォルダに保存されます。iCloud Driveなどのクラウドサービスを選択した場合、PDFの取り扱いはそのサービスの規約とプライバシーポリシーに従います。"),
        ("第三者への提供", "開発者が利用者の情報を第三者へ提供することはありません。共有機能を使った場合に限り、利用者が選んだ相手やアプリへPDFが渡されます。"),
        ("保存期間と削除", "アプリ内の情報は、設定画面で消去するか、アプリを削除すると消去されます。保存したPDFはアプリを削除しても残るため、「閲覧」タブまたは「ファイル」アプリから削除してください。"),
        ("お問い合わせ", "本ポリシーに関するお問い合わせは、App Storeの製品ページにあるサポート先までご連絡ください。")
    ]

    var body: some View {
        List {
            ForEach(sections, id: \.title) { section in
                Section(section.title) { Text(section.body) }
            }
            Link("ウェブで表示", destination: URL(string: "https://itaku3.github.io/invoice-maker-ios/")!)
            Text("制定日: 2026年12月29日").font(.footnote).foregroundStyle(.secondary)
        }
        .navigationTitle("プライバシーポリシー")
        .navigationBarTitleDisplayMode(.inline)
    }
}
