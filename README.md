# 請求書作成

iPhoneで請求書を作り、A4のPDFとして保存・共有できるアプリです。SwiftUIで作られています。

広告、トラッキング、アカウント登録はありません。入力した内容を開発者のサーバーへ送ることもありません。

[プライバシーポリシー](https://itaku3.github.io/invoice-maker-ios/) ・ [お問い合わせ](https://github.com/iTaku3/invoice-maker-ios/issues) ・ [ライセンス](LICENSE)

App Storeでの公開は準備中です。

## できること

- 請求先、明細、振込先、支払期日を入力して、A4のPDFを作成
- 明細が多い場合は、自動で複数ページに分割
- 請求元と振込先の初期値を保存
- 繰り返し使う内容をテンプレートとして保存・編集
- 作成したPDFの一覧表示、プレビュー、共有、削除

消費税の内訳と登録番号の欄はないため、適格請求書（インボイス）には対応していません。

## PDFの保存先

初回のPDF作成時、または設定タブから保存先フォルダを選択してください。PDFは、選択したフォルダの中に `請求先名/yyyy-MM-dd.pdf` として保存されます。

同じ請求先・同じ日付のPDFがすでにある場合は、別の名前で保存するか上書きするかを確認します。

## ビルド方法

iOS 18以降に対応しています。外部ライブラリは使用していません。

1. `InvoiceMaker.xcodeproj` をXcode 16以降で開く
2. Xcode > Settings > ComponentsでiOS Simulatorのダウンロードが完了するまで待つ
3. 上部の実行先からiPhoneのSimulatorを選択してRun

Simulatorでは署名設定は不要です。実機で動かす場合は、Target > Signing & Capabilitiesでご自身の開発チームを選び、Bundle Identifierを一意のものに変更してください。

## 開発への参加

不具合の報告や提案は[Issues](https://github.com/iTaku3/invoice-maker-ios/issues)へお願いします。Issuesは誰でも閲覧できるため、口座番号や請求先などの情報は書き込まないでください。

Pull Requestで提供されたコードは、このプロジェクトと同じライセンスで受け入れます。

## ライセンス

Copyright 2026 iTaku3

[Apache License 2.0](LICENSE)で公開しています。
