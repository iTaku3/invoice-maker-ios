# 請求書作成

iPhone向けのSwiftUI請求書作成アプリです。フォームからA4 PDFを生成し、Filesで選択したフォルダの中へ `請求先名/yyyy-MM-dd.pdf` として保存します。

## 起動

1. `InvoiceMaker.xcodeproj` をXcode 16以降で開く
2. Xcode > Settings > ComponentsでiOS Simulatorのダウンロードが完了するまで待つ
3. 上部の実行先からiPhone 17 Simulatorを選択してRun

Simulatorでは署名設定は不要です。実機で動かす場合のみ、Target > Signing & Capabilitiesで開発チームを選び、必要に応じて一意のBundle Identifierへ変更してください。

初回のPDF作成時、または設定タブから保存先フォルダを選択してください。同じ請求先・同じ日付のPDFがすでにある場合は、別の名前で保存するか上書きするかを確認します。

## プライバシーポリシー

https://itaku3.github.io/invoice-maker-ios/
