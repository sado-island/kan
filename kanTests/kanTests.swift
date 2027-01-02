//
//  kanTests.swift
//  kanTests
//
//  Created by 上山 新二 on 2018/02/22.
//  Copyright © 2018年 上山 新二. All rights reserved.
//

import XCTest
@testable import kan

class kanTests: XCTestCase {
    
    // 国立国会図書館「日本の暦」の六十干支の表。甲子は国立天文台の表に合わせて「かっし」も載せる
    private let expected = [
        ("甲子", "かっし・こうし"), ("乙丑", "いっちゅう"), ("丙寅", "へいいん"), ("丁卯", "ていぼう"), ("戊辰", "ぼしん"),
        ("己巳", "きし"), ("庚午", "こうご"), ("辛未", "しんび"), ("壬申", "じんしん"), ("癸酉", "きゆう"),
        ("甲戌", "こうじゅつ"), ("乙亥", "いつがい"), ("丙子", "へいし"), ("丁丑", "ていちゅう"), ("戊寅", "ぼいん"),
        ("己卯", "きぼう"), ("庚辰", "こうしん"), ("辛巳", "しんし"), ("壬午", "じんご"), ("癸未", "きび"),
        ("甲申", "こうしん"), ("乙酉", "いつゆう"), ("丙戌", "へいじゅつ"), ("丁亥", "ていがい"), ("戊子", "ぼし"),
        ("己丑", "きちゅう"), ("庚寅", "こういん"), ("辛卯", "しんぼう"), ("壬辰", "じんしん"), ("癸巳", "きし"),
        ("甲午", "こうご"), ("乙未", "いつび"), ("丙申", "へいしん"), ("丁酉", "ていゆう"), ("戊戌", "ぼじゅつ"),
        ("己亥", "きがい"), ("庚子", "こうし"), ("辛丑", "しんちゅう"), ("壬寅", "じんいん"), ("癸卯", "きぼう"),
        ("甲辰", "こうしん"), ("乙巳", "いつし"), ("丙午", "へいご"), ("丁未", "ていび"), ("戊申", "ぼしん"),
        ("己酉", "きゆう"), ("庚戌", "こうじゅつ"), ("辛亥", "しんがい"), ("壬子", "じんし"), ("癸丑", "きちゅう"),
        ("甲寅", "こういん"), ("乙卯", "いつぼう"), ("丙辰", "へいしん"), ("丁巳", "ていし"), ("戊午", "ぼご"),
        ("己未", "きび"), ("庚申", "こうしん"), ("辛酉", "しんゆう"), ("壬戌", "じんじゅつ"), ("癸亥", "きがい"),
    ]
    
    private func kanji(year : Int) -> String {
        return MainData.kanshi(at: MainData.kanshiIndex(year: year)).kanji
    }
    
    override func tearDown() {
        MainData.now = { Date() }
        super.tearDown()
    }
    
    private func setYear(_ year : Int) {
        let date = Calendar(identifier: .gregorian).date(from: DateComponents(year: year, month: 6, day: 1))!
        MainData.now = { date }
    }
    
    private func makeMainViewController() -> ViewController {
        let storyboard = UIStoryboard(name: "Main", bundle: Bundle(for: ViewController.self))
        let tab = storyboard.instantiateInitialViewController() as! TabBarController
        let controller = tab.viewControllers![0] as! ViewController
        controller.loadViewIfNeeded()
        return controller
    }
    
    // 読みを表示してから次の問題に進む。今年の干支以外が出るまで繰り返す
    private func goToOtherQuestion(_ controller : ViewController) {
        let thisYear = kanji(year: MainData.thisYear)
        repeat {
            controller.onTap(UITapGestureRecognizer())
            controller.onTap(UITapGestureRecognizer())
        } while controller.mainView.kanjiLabel.text == thisYear
    }
    
    // MARK: - 干支の一覧と読み
    
    func testAllKanshi() {
        let all = MainData.allKanshi()
        XCTAssertEqual(all.kan.count, 10)
        XCTAssertEqual(all.shi.count, 12)
        XCTAssertEqual(all.kanshi.map { $0.kanji }, expected.map { $0.0 })
        XCTAssertEqual(all.kanshi.map { $0.on }, expected.map { $0.1 })
    }
    
    func testKun() {
        XCTAssertEqual(MainData.kanshi(at: 0).kun, "きのえね")
        XCTAssertEqual(MainData.kanshi(at: 22).kun, "ひのえいぬ")
        XCTAssertEqual(MainData.kanshi(at: 59).kun, "みずのとい")
    }
    
    // 十干だけの一覧では「乙」は「おつ」のまま
    func testOtsuAlone() {
        XCTAssertEqual(MainData.allKanshi().kan[1].on, "おつ")
    }
    
    // MARK: - 西暦から干支
    
    func testKanshiOfYear() {
        XCTAssertEqual(kanji(year: 4), "甲子")
        XCTAssertEqual(kanji(year: 1582), "壬午")
        XCTAssertEqual(kanji(year: 1868), "戊辰")  // 戊辰戦争
        XCTAssertEqual(kanji(year: 1924), "甲子")  // 甲子園
        XCTAssertEqual(kanji(year: 2027), "丁未")
        XCTAssertEqual(kanji(year: 3), "癸亥")  // 割り算の余りが負になる年
    }
    
    func testYears() {
        let years = MainData.years(kanshiIndex: MainData.kanshiIndex(year: 1868))
        XCTAssertEqual(Array(years.prefix(6)), [1628, 1688, 1748, 1808, 1868, 1928])
        for index in 0..<60 {
            for year in MainData.years(kanshiIndex: index) {
                XCTAssertEqual(MainData.kanshiIndex(year: year), index)
                XCTAssertTrue((1582...MainData.thisYear).contains(year))
            }
        }
    }
    
    // MARK: - 問題
    
    func testSetThisYear() {
        let data = MainData()
        data.setThisYear()
        XCTAssertEqual(data.kanshi.kanji, kanji(year: MainData.thisYear))
    }
    
    func testRefreshMakesValidKanshi() {
        let valid = Set(expected.map { $0.0 })
        let data = MainData()
        for _ in 0..<1000 {
            data.refresh()
            XCTAssertTrue(valid.contains(data.kanshi.kanji))
        }
    }
    
    // 直前と同じ干支は続かず、それ以外の59個はどれも出る
    func testRefreshNeverRepeats() {
        let data = MainData()
        var seen = Set<String>()
        for _ in 0..<5000 {
            let previous = data.kanshi.kanji
            data.refresh()
            XCTAssertNotEqual(data.kanshi.kanji, previous)
            seen.insert(data.kanshi.kanji)
        }
        XCTAssertEqual(seen.count, 60)
    }
    
    // MARK: - 練習画面
    
    private let notifications = [UIApplication.willEnterForegroundNotification,
                                 UIApplication.significantTimeChangeNotification]
    
    // 同じ年のうちは、復帰しても日付が変わっても練習の続きのまま
    func testKeepsQuestionInSameYear() {
        setYear(2027)
        let controller = makeMainViewController()
        XCTAssertEqual(controller.mainView.kanjiLabel.text, "丁未")
        goToOtherQuestion(controller)
        controller.onTap(UITapGestureRecognizer())  // 読みを表示
        let question = controller.mainView.kanjiLabel.text
        let answer = controller.mainView.answerLabel.text
        for name in notifications {
            NotificationCenter.default.post(name: name, object: nil)
            XCTAssertEqual(controller.mainView.kanjiLabel.text, question)
            XCTAssertEqual(controller.mainView.answerLabel.text, answer)
        }
    }
    
    // 年が変わったら、新しい年の干支を問題にする
    func testShowsNewYear() {
        for name in notifications {
            setYear(2027)
            let controller = makeMainViewController()
            goToOtherQuestion(controller)
            controller.onTap(UITapGestureRecognizer())
            setYear(2028)
            NotificationCenter.default.post(name: name, object: nil)
            XCTAssertEqual(controller.mainView.kanjiLabel.text, "戊申")
            XCTAssertEqual(controller.mainView.answerLabel.text, "")
        }
    }
    
    // 幅320の小さい画面でも、60個すべての読みが縮小の範囲でカードに収まる
    func testAnswersFitInCard() {
        let mainView = makeMainViewController().mainView!
        mainView.frame = CGRect(x: 0, y: 0, width: 320, height: 568)
        for kanshi in MainData.allKanshi().kanshi {
            mainView.showData(kanji: kanshi.kanji, on: kanshi.on, kun: kanshi.kun)
            mainView.setNeedsLayout()
            mainView.layoutIfNeeded()
            let label = mainView.answerLabel!
            XCTAssertGreaterThan(label.bounds.width, 0)
            XCTAssertLessThanOrEqual(label.bounds.width, mainView.cardView.bounds.width - 32 + 0.5, kanshi.kanji)
            XCTAssertGreaterThanOrEqual(label.bounds.width / label.intrinsicContentSize.width, 0.7, kanshi.kanji)
        }
    }
    
    // MARK: - 和暦
    
    func testWareki() {
        XCTAssertEqual(Wareki.names(year: 1582), ["天正10年"])
        XCTAssertEqual(Wareki.names(year: 1900), ["明治33年"])
        XCTAssertEqual(Wareki.names(year: 2027), ["令和9年"])
    }
    
    // 改元のあった年は両方の元号を返す
    func testWarekiInYearOfChange() {
        XCTAssertEqual(Wareki.names(year: 1868), ["慶応4年", "明治元年"])
        XCTAssertEqual(Wareki.names(year: 1912), ["明治45年", "大正元年"])
        XCTAssertEqual(Wareki.names(year: 1926), ["大正15年", "昭和元年"])
        XCTAssertEqual(Wareki.names(year: 1989), ["昭和64年", "平成元年"])
        XCTAssertEqual(Wareki.names(year: 2019), ["平成31年", "令和元年"])
    }
    
}
