# 審査への回答（Guideline 2.1 - Information Needed）

対象: 1.0（ビルド1）、2026-12-30に受領。
下の英文を、App Reviewへの返信と「App Review Information」のNotesの両方に入れる。
2026-12-30に画面収録を添えて返信し、再提出した。
提出用の動画は2026-12-30にiOS 27.3.1のiPhone 17で収録した（`tmp/submission/app_review_recording.mp4`、Git管理外）。

## 回答文

```text
Hello App Review Team,

Thank you for your review. Here is the information you requested.

1. Screen recording
A screen recording captured on a physical iPhone 17 running iOS 27.3.1 is attached to our reply in App Store Connect. It starts with launching the app and shows the typical flow: entering invoice details, saving them as a template, creating and saving the PDF, loading the template, viewing the PDF, opening the share sheet, and the settings screen. All names and bank details shown are sample data. The app has no account registration or login, no user-generated content shared with other users, and no paid content, so those flows do not exist.

2. Purpose and target audience
The app creates invoices as A4 PDF files on iPhone. It is for freelancers, sole proprietors and people with side jobs in Japan who send invoices to business clients. Preparing an invoice usually means adjusting a spreadsheet layout on a computer. With this app, the user enters the client, line items and bank details, and the app calculates the total and lays out the PDF. Frequently used invoices can be saved as templates. The app is offered to the general public, not to a specific company or organization.

3. How to set up and use the main features
No login, credentials or sample files are required. The interface is in Japanese.
(1) Open the "作成" (Create) tab. Enter the client name, subject, issuer, bank details and at least one line item. Any sample text is fine.
(2) Tap "PDFを作成して保存" (Create and save PDF) at the bottom. If any fields are empty, an alert lists them; tap "このまま作成" (Create anyway) to continue.
(3) The first time only, a folder picker appears. Choose or create a folder under "On My iPhone" and tap Open. The PDF is saved there.
(4) Open the "閲覧" (View) tab and tap the invoice to preview it. Use the share button at the top right to share it. Swipe left on an invoice in the list to delete it.
(5) Optional: in the "設定" (Settings) tab, register default issuer and bank details, change the save folder, and manage templates.

4. External services
None. The app uses only Apple's system frameworks and has no third-party SDKs, analytics, advertising, authentication, payment processing or AI services. Invoice data is not sent to any server of ours. PDFs are saved to the folder the user selects in the system file picker; if the user selects a cloud folder such as iCloud Drive, that service stores the file. The privacy policy screen has a link that opens our policy web page in the browser.

5. Regional differences
There are none. The app's features and content are the same in all regions. The interface is in Japanese, amounts are in Japanese yen, and the app is currently made available only in Japan.

6. Regulated industry or protected third-party material
Not applicable. The app only creates PDF documents. It does not process payments, transfer money, connect to banks, or provide financial, tax or legal services. Bank details are plain text typed by the user and printed on the invoice. The app contains no protected third-party material.

7. In-App Purchase
None. The app is free, and there is nothing to purchase in the app.

Thank you for your time. Please let us know if you need anything else.
```

## 画面収録の手順（借りたiPhone 17で撮る）

Macにケーブルでつなぎ、`device_recording/` の自動操作で撮る。入力はすべて見本データ。

iPhoneでの準備（持ち主の了解を得て、手で行う）
1. 最新のiOSに更新する。表示言語は日本語にする
2. ケーブルでMacにつなぎ、「このコンピュータを信頼」を選ぶ
3. 「設定」→「プライバシーとセキュリティ」→「デベロッパモード」をオンにして再起動する
4. おやすみモードをオン、自動ロックを「なし」にする
5. 共有画面に連絡先の候補が出ないよう、「設定」→「Siri」→「提案」→「共有中に表示」をオフにする（`testC_ShareSuggestionsOff`で自動化済み。`testD_ShareSuggestionsOn`でオンに戻せる）

自動操作の用意: プロジェクトの写しを作り、`run_device.sh` と `patch.py` をその直下に、`ReviewFlowTests.swift` を `ReviewUITests/` に置く。`InvoiceMaker.xcodeproj/xcshareddata/xcschemes/` を作ってから `patch.py` を実行する（元のプロジェクトは変えない）。

自動で行うこと（`run_device.sh <UDID> <段階>`）
1. `build`: アプリと自動操作をビルドする（このiPhoneを開発者アカウントに登録する）
2. `prepare`: 見本用フォルダ「請求書サンプル」を作り、アプリを入れ直す。フォルダ選択で本人のファイル名が映るのを防ぐため
3. `record`: 起動、入力、テンプレートの保存、PDFの作成と保存、テンプレートの読み込み、閲覧、共有画面、設定までを操作し、録画する（約2分30秒）
4. `cleanup`: アプリと自動操作用のアプリを削除する

終わったら、手で「ファイル」アプリの「請求書サンプル」を削除し、2〜5で変えた設定を元に戻す。
録画は送る前に最初から最後まで見て、個人情報が映っていないことを確かめる。

収録で気をつけること
- 共有画面には連絡先の名前と写真が出る。準備の5が必須
- 冒頭のホーム画面に、持ち主のアプリなどが映る。アプリを起動する直前まで切り落とす
