<p align="center">
  <img src="docs/images/header.png" alt="「請求書を、iPhoneで。」という見出しと、A4の請求書PDFを表示したiPhoneの画面" width="100%">
</p>

<p align="center">
  <img src="docs/images/icon.png" alt="請求書作成のアプリアイコン" width="96">
</p>

<h1 align="center">請求書作成</h1>

<p align="center">
  請求先と明細を入力するだけ。整ったA4の請求書PDFが、iPhoneひとつでできあがります。
</p>

<p align="center">
  <a href="https://itaku3.github.io/invoice-maker-ios/">プライバシーポリシー</a> ・
  <a href="https://github.com/iTaku3/invoice-maker-ios/issues">お問い合わせ</a> ・
  <a href="LICENSE">ライセンス</a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/iOS-18.0%2B-1463EB" alt="iOS 18.0以降">
  <img src="https://img.shields.io/badge/SwiftUI-1463EB" alt="SwiftUI">
  <img src="https://img.shields.io/badge/%E5%A4%96%E9%83%A8%E3%83%A9%E3%82%A4%E3%83%96%E3%83%A9%E3%83%AA-%E3%81%AA%E3%81%97-1463EB" alt="外部ライブラリなし">
  <img src="https://img.shields.io/badge/License-Apache_2.0-1463EB" alt="Apache License 2.0">
</p>

広告、トラッキング、アカウント登録はありません。入力した内容を開発者のサーバーへ送ることもありません。

App Storeでの公開は準備中です。

## 画面

| <img src="docs/images/01_pdf.png" alt="「請求書を、iPhoneで。」作成した請求書PDFのプレビュー画面" width="260"> | <img src="docs/images/02_input.png" alt="「上から順に、入れるだけ。」請求先や期日の入力画面" width="260"> | <img src="docs/images/03_items.png" alt="「計算は、おまかせ。」明細と合計金額の画面" width="260"> |
| :---: | :---: | :---: |
| <img src="docs/images/04_template.png" alt="「毎月の請求も、すぐに。」テンプレートを選ぶ画面" width="260"> | <img src="docs/images/05_settings.png" alt="「自分の情報は、一度だけ。」請求元と振込先の初期値の設定画面" width="260"> | <img src="docs/images/06_list.png" alt="「作った請求書を、ひと目で。」作成した請求書の一覧画面" width="260"> |

画面の会社名、連絡先、口座番号はすべて見本です。

## できること

**計算とレイアウトは、アプリにおまかせ**

- 単価と数量から、金額と合計を自動で計算
- 支払期日には、発行日の1か月後を自動で設定（変更もできます）
- 明細が9件以上になると、自動で複数ページに分割
- 未入力の項目があれば、作成前にお知らせ

**2回目からは、もっと手早く**

- 請求元と振込先を登録しておけば、新しい請求書に自動で入力
- よく使う請求内容を、テンプレートとして保存・編集
- テンプレートを読み込むと、発行日は今日の日付に更新

**作った請求書が散らからない**

- 自分で選んだフォルダに、請求先ごとに分けて保存
- 一覧からプレビュー、共有、削除
- 同じ名前のPDFがあるときは、別の名前で保存するか上書きするかを確認

## できあがる請求書

<p align="center">
  <img src="docs/images/invoice.png" alt="見本の請求書PDF。請求先、請求元、件名、明細、合計金額、備考、振込先、支払期限が1枚にまとまっている" width="560">
</p>

## 使い方

1. 「作成」タブで、請求先、件名、明細、振込先を入力する
2. 「PDFを作成して保存」を押す（初回のみ、保存先のフォルダを選ぶ）
3. 「閲覧」タブで仕上がりを確認し、メールなどで共有する

PDFは、選んだフォルダの中に次の形で保存されます。

```text
選んだフォルダ/
├── 株式会社サンプル/
│   ├── 2026-11-30.pdf
│   └── 2026-12-30.pdf
└── 見本商事株式会社/
    └── 2026-12-25.pdf
```

保存先は、設定タブからいつでも変更できます。

## ご利用の前に

- 適格請求書（インボイス）には対応していません。登録番号の欄、消費税の自動計算や内訳の表示はありません。
- 宛名の敬称は「御中」で固定です。

## 開発

SwiftUIで作られています。外部ライブラリは使用していません。

### ビルド方法

1. `InvoiceMaker.xcodeproj` をXcode 16以降で開く
2. Xcode > Settings > ComponentsでiOS Simulatorのダウンロードが完了するまで待つ
3. 上部の実行先からiPhoneのSimulatorを選択してRun

Simulatorでは署名設定は不要です。実機で動かす場合は、Target > Signing & Capabilitiesでご自身の開発チームを選び、Bundle Identifierを一意のものに変更してください。

### ファイル構成

| ファイル | 役割 |
| --- | --- |
| [InvoiceFormView.swift](InvoiceMaker/InvoiceFormView.swift) | 「作成」タブの入力画面 |
| [InvoiceListView.swift](InvoiceMaker/InvoiceListView.swift) | 「閲覧」タブの一覧とPDFプレビュー |
| [SettingsView.swift](InvoiceMaker/SettingsView.swift) | 保存先、初期値、テンプレートの設定 |
| [TemplateEditView.swift](InvoiceMaker/TemplateEditView.swift) | テンプレートの編集画面 |
| [InvoicePDFRenderer.swift](InvoiceMaker/InvoicePDFRenderer.swift) | A4のPDFの描画 |
| [InvoiceStore.swift](InvoiceMaker/InvoiceStore.swift) | 入力内容、テンプレート、PDFの保存と読み込み |
| [Models.swift](InvoiceMaker/Models.swift) | 請求書、明細、テンプレートのデータ |

App Storeの掲載文と画像は [AppStore](AppStore) にあります。

### 開発への参加

不具合の報告や提案は[Issues](https://github.com/iTaku3/invoice-maker-ios/issues)へお願いします。Issuesは誰でも閲覧できるため、口座番号や請求先などの情報は書き込まないでください。

Pull Requestで提供されたコードは、このプロジェクトと同じライセンスで受け入れます。

## ライセンス

Copyright 2026 iTaku3

[Apache License 2.0](LICENSE)で公開しています。
