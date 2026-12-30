import XCTest

/// 審査に出す画面収録用の操作。入力はすべて見本データ。
final class ReviewFlowTests: XCTestCase {
    let app = XCUIApplication()

    override func setUp() { continueAfterFailure = false }

    func pause(_ s: Double = 1.0) { Thread.sleep(forTimeInterval: s) }

    /// 画面外の要素が見えるまで、少しずつスクロールする。
    func reveal(_ e: XCUIElement, max: Int = 14) {
        var lastY: CGFloat?
        for _ in 0..<max {
            if e.exists && e.isHittable {
                let y = e.frame.maxY
                // 目安の位置まで来たか、画面の一番下に着いて動かなくなったら終わる。
                if y < app.frame.height * 0.80 { return }
                if let lastY, abs(lastY - y) < 2 { return }
                lastY = y
            }
            let a = app.coordinate(withNormalizedOffset: CGVector(dx: 0.97, dy: 0.42))
            let b = app.coordinate(withNormalizedOffset: CGVector(dx: 0.97, dy: 0.22))
            a.press(forDuration: 0.05, thenDragTo: b)
        }
    }

    func closeKeyboard() {
        let done = app.buttons["完了"].firstMatch
        if done.waitForExistence(timeout: 2) { done.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap() }
        pause(0.4)
    }

    func fill(_ label: String, _ text: String) {
        let f = app.textFields[label].firstMatch
        reveal(f)
        XCTAssertTrue(f.waitForExistence(timeout: 5), "入力欄がない: \(label)")
        f.tap()
        f.typeText(text)
        closeKeyboard()
    }

    func testReviewFlow() throws {
        XCUIDevice.shared.press(.home)
        pause(1)
        app.launch()
        XCTAssertTrue(app.navigationBars["請求書を作成"].waitForExistence(timeout: 20))
        pause(2)

        fill("請求先名（例：株式会社〇〇）", "株式会社サンプル")
        fill("請求内容・件名", "Webサイト制作")
        fill("名前（請求元名）", "見本 太郎")
        fill("MAIL", "sample@example.com")
        fill("TEL", "0312345678")
        fill("金融機関名", "見本銀行")
        fill("金融機関コード", "0000")
        fill("店名", "本店")
        fill("店番", "000")
        fill("口座番号", "0000000")
        fill("口座名義", "ミホン タロウ")
        fill("内容", "デザイン制作")

        let price = app.textFields["単価"].firstMatch
        reveal(price)
        price.tap()
        price.coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.5)).tap()
        price.typeText(XCUIKeyboardKey.delete.rawValue + "50000")
        closeKeyboard()
        app.steppers.firstMatch.buttons.element(boundBy: 1).tap()
        pause()
        XCTAssertTrue(app.staticTexts["¥100,000"].waitForExistence(timeout: 3), "合計が100,000円でない")

        // 入力内容をテンプレートとしても残す。
        let toggle = app.switches["入力内容をテンプレートとして保存"].firstMatch
        reveal(toggle)
        let knob = toggle.switches.firstMatch
        (knob.exists ? knob : toggle).tap()
        fill("テンプレート名（任意）", Self.template)

        let create = app.buttons["PDFを作成して保存"].firstMatch
        reveal(create)
        pause()
        create.tap()
        chooseFolderIfNeeded()

        let saved = app.alerts["お知らせ"]
        XCTAssertTrue(saved.waitForExistence(timeout: 15), "保存完了の表示が出ない")
        XCTAssertTrue(saved.staticTexts.containing(NSPredicate(format: "label CONTAINS 'PDFを保存しました'")).firstMatch.exists)
        pause(2)
        saved.buttons["OK"].tap()
        pause()

        loadTemplate()
        viewShareSettings()
    }

    static let template = "Web制作の請求"

    /// 入力を消してから、保存したテンプレートを読み込む。
    func loadTemplate() {
        app.navigationBars["請求書を作成"].buttons["クリア"].tap()
        pause()
        let picker = app.buttons.matching(NSPredicate(format: "label BEGINSWITH '読み込む'")).firstMatch
        for _ in 0..<5 where !(picker.exists && picker.isHittable) { app.swipeDown() }
        let client = app.textFields["請求先名（例：株式会社〇〇）"].firstMatch
        XCTAssertNotEqual(client.value as? String, "株式会社サンプル", "入力が消えていない")
        pause(1.5)
        picker.tap()
        let item = app.buttons[Self.template].firstMatch
        XCTAssertTrue(item.waitForExistence(timeout: 5), "テンプレートが選べない")
        pause()
        item.tap()
        pause(2)
        XCTAssertEqual(client.value as? String, "株式会社サンプル", "テンプレートが読み込まれない")
        attach("template")
    }

    func viewShareSettings() {
        app.tabBars.buttons["閲覧"].tap()
        let row = app.cells.firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 10))
        pause(1.5)
        row.tap()
        let bar = app.navigationBars.matching(NSPredicate(format: "identifier ENDSWITH '.pdf'")).firstMatch
        XCTAssertTrue(bar.waitForExistence(timeout: 8), "PDFの画面が開かない")
        pause(3.5)
        dump("pdf")
        bar.buttons.element(boundBy: bar.buttons.count - 1).tap()
        pause(3)
        dump("share")
        closeShareSheet()
        app.tabBars.buttons["設定"].tap()
        XCTAssertTrue(app.navigationBars["設定"].waitForExistence(timeout: 5), "設定の画面が開かない")
        pause(1.5)
        app.swipeUp(velocity: .slow)
        pause(1.5)
        attach("settings")
    }

    func closeShareSheet() {
        let sheet = app.otherElements["ActivityListView"]
        XCTAssertTrue(sheet.exists, "共有画面が開かない")
        let close = app.buttons.matching(NSPredicate(format: "label IN {'閉じる', 'Close'}")).firstMatch
        if close.exists { close.tap() }
        else {
            // 共有画面の外側をタップして閉じる。
            let y = sheet.frame.maxY < app.frame.height * 0.7 ? 0.80 : 0.06
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: y)).tap()
        }
        XCTAssertTrue(sheet.waitForNonExistence(timeout: 5), "共有画面が閉じない")
        pause(1)
    }

    /// 作成済みの請求書がある状態で、閲覧から先だけを確認する。
    func testShareOnly() throws {
        app.launch()
        viewShareSettings()
    }

    func dump(_ name: String) {
        attach(name)
        let tree = XCTAttachment(string: app.debugDescription)
        tree.name = name + "-tree"; tree.lifetime = .keepAlways; add(tree)
    }

    static let folder = "請求書サンプル"

    /// フォルダ選択画面が、見本用フォルダの中を表示しているか。
    var insideFolder: Bool {
        app.navigationBars["FullDocumentManagerViewControllerNavigationBar"].descendants(matching: .any)
            .matching(NSPredicate(format: "label BEGINSWITH %@", Self.folder)).firstMatch.exists
    }

    /// 「このiPhone内」の見本用フォルダへ移動する。なければ作る。
    func goToFolder() {
        if insideFolder { return }
        let browse = app.tabBars["DOC.browsingModeTabBar"].buttons["ブラウズ"]
        browse.tap(); pause(1.5)
        let bar = app.navigationBars["FullDocumentManagerViewControllerNavigationBar"]
        if insideFolder { return }
        if !bar.staticTexts["このiPhone内"].exists {
            // 別の場所が開いたときは、場所の一覧まで戻ってから選ぶ。
            let local = app.cells.staticTexts["このiPhone内"].firstMatch
            for _ in 0..<4 where !local.exists { browse.tap(); pause(1) }
            if local.exists { local.tap(); pause(1.5) }
        }
        let target = app.cells.matching(NSPredicate(format: "label BEGINSWITH %@", Self.folder)).firstMatch
        if target.waitForExistence(timeout: 1) { target.tap() }
        else {
            app.buttons["TopOverflowBarButtonItem"].firstMatch.tap(); pause(1)
            app.buttons["新規フォルダ"].firstMatch.tap(); pause(1.5)
            app.typeText(Self.folder + "\n")
        }
        pause(2)
    }

    func chooseFolderIfNeeded() {
        let open = app.buttons["DOCPicker.actionButton"]
        guard open.waitForExistence(timeout: 4) else { return }
        pause(3)
        attach("first")
        goToFolder()
        dump("chosen")
        XCTAssertTrue(insideFolder, "見本用フォルダを開けていない")
        open.tap()
    }

    func openPickerFromBlankForm() {
        let create = app.buttons["PDFを作成して保存"].firstMatch
        for _ in 0..<4 where !create.isHittable { app.swipeUp(velocity: .fast) }
        create.tap()
        app.buttons["このまま作成"].firstMatch.tap()
        XCTAssertTrue(app.buttons["DOCPicker.actionButton"].waitForExistence(timeout: 6), "フォルダ選択画面が出ない（保存先が設定済み）")
        pause(3)
    }

    /// 収録前の準備。見本用フォルダへ一度保存し、その請求書を削除する。
    /// このあとアプリを入れ直すと、フォルダ選択は見本用フォルダから始まる。
    func testA_Prepare() throws {
        app.launch()
        openPickerFromBlankForm()
        goToFolder()
        XCTAssertTrue(insideFolder)
        app.buttons["DOCPicker.actionButton"].tap()
        let saved = app.alerts["お知らせ"]
        XCTAssertTrue(saved.waitForExistence(timeout: 15))
        saved.buttons["OK"].tap()
        app.tabBars.buttons["閲覧"].tap()
        let row = app.cells.firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 10))
        // 見本用フォルダの中だけが対象。前回の収録で残った見本もここで消す。
        for _ in 0..<5 where row.exists {
            row.swipeLeft()
            app.buttons["削除"].firstMatch.tap()
            let confirm = app.alerts["請求書を削除しますか？"]
            XCTAssertTrue(confirm.waitForExistence(timeout: 5))
            confirm.buttons["削除"].tap()
            pause(1.5)
        }
        XCTAssertTrue(app.staticTexts["請求書はまだありません"].waitForExistence(timeout: 5), "削除後の一覧が空でない")
    }

    /// 入れ直したあと、選択画面が見本用フォルダから始まるか。
    func testB_CheckStart() throws {
        app.launch()
        openPickerFromBlankForm()
        dump("reopen")
        XCTAssertTrue(insideFolder, "見本用フォルダから始まらない")
    }

    /// 「設定」のSiriの画面で、共有時に連絡先の候補を出す項目をオフにする。
    func testC_ShareSuggestionsOff() throws { try setShareSuggestions(on: false) }
    func testD_ShareSuggestionsOn() throws { try setShareSuggestions(on: true) }

    func setShareSuggestions(on: Bool) throws {
        let prefs = XCUIApplication(bundleIdentifier: "com.apple.Preferences")
        prefs.terminate(); prefs.launch()
        func find(_ q: XCUIElementQuery, _ format: String, scrolls: Int) -> XCUIElement? {
            let e = q.matching(NSPredicate(format: format)).firstMatch
            for _ in 0...scrolls {
                if e.exists && e.isHittable { return e }
                prefs.swipeUp(velocity: 900)
            }
            return nil
        }
        func tree(_ name: String) {
            let t = XCTAttachment(string: prefs.debugDescription); t.name = name + "-tree"; t.lifetime = .keepAlways; add(t)
        }
        pause(1)
        guard let siri = find(prefs.buttons, "label CONTAINS 'Siri' AND NOT label CONTAINS '最適化'", scrolls: 6) else { tree("root"); return XCTFail("Siriの項目がない") }
        siri.tap(); pause(1.5)
        // iOS 27では「Siri」→「提案」の中にある。
        guard let suggest = find(prefs.buttons, "label == '提案'", scrolls: 6) else { tree("siri"); return XCTFail("提案の項目がない") }
        suggest.tap(); pause(1.5)
        guard let sw = find(prefs.switches, "label CONTAINS '共有'", scrolls: 6) else { tree("siri"); return XCTFail("共有時の項目がない") }
        tree("siri")
        let want = on ? "1" : "0"
        print("SHARE_LABEL=\(sw.label) BEFORE=\(sw.value ?? "")")
        if sw.value as? String != want {
            let inner = sw.switches.firstMatch
            (inner.exists ? inner : sw).tap(); pause(1)
        }
        print("SHARE_AFTER=\(sw.value ?? "")")
        attach("switch")
        XCTAssertEqual(sw.value as? String, want)
    }

    func attach(_ name: String) {
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        a.name = name; a.lifetime = .keepAlways; add(a)
    }
}
