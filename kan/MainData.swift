//
//  MainData.swift
//  kan
//
//  Created by 上山 新二 on 2018/02/22.
//  Copyright © 2018年 上山 新二. All rights reserved.
//

import Foundation


class MainData {
    
    typealias ResultData = (kanji : String, on : String, kun : String)
    
    fileprivate static let numOfKan = 10;
    fileprivate static let numOfShi = 12;
    fileprivate static let numOfKanshi = 60; // 10と12の最小公倍数
    
    // 問題の干支が、allKanshi()の何番目か
    fileprivate var index = Int.random(in: 0..<MainData.numOfKanshi)
    
    var kanshi : ResultData {
        return MainData.kanshi(at: index)
    }
    
    fileprivate static let kans = [
        (kanji : "甲", on : "こう", kun : "きのえ"),
        (kanji : "乙", on : "おつ", kun : "きのと"),
        (kanji : "丙", on : "へい", kun : "ひのえ"),
        (kanji : "丁", on : "てい", kun : "ひのと"),
        (kanji : "戊", on : "ぼ", kun : "つちのえ"),
        (kanji : "己", on : "き", kun : "つちのと"),
        (kanji : "庚", on : "こう", kun : "かのえ"),
        (kanji : "辛", on : "しん", kun : "かのと"),
        (kanji : "壬", on : "じん", kun : "みずのえ"),
        (kanji : "癸", on : "き", kun : "みずのと"),
        ]
    
    fileprivate static let shis = [
        (kanji : "子", on : "し", kun : "ね"),
        (kanji : "丑", on : "ちゅう", kun : "うし"),
        (kanji : "寅", on : "いん", kun : "とら"),
        (kanji : "卯", on : "ぼう", kun : "う"),
        (kanji : "辰", on : "しん", kun : "たつ"),
        (kanji : "巳", on : "し", kun : "み"),
        (kanji : "午", on : "ご", kun : "うま"),
        (kanji : "未", on : "び", kun : "ひつじ"),
        (kanji : "申", on : "しん", kun : "さる"),
        (kanji : "酉", on : "ゆう", kun : "とり"),
        (kanji : "戌", on : "じゅつ", kun : "いぬ"),
        (kanji : "亥", on : "がい", kun : "い"),
        ]
    
    // 十干と十二支の音読みをつなげただけでは正しくならない干支の音読み
    // 国立国会図書館「日本の暦」と国立天文台の六十干支の表による
    fileprivate static let specialOns = [
        "甲子" : "かっし・こうし",
        "乙丑" : "いっちゅう",
    ]
    
    // 六十干支のindex番目(0が甲子)
    static func kanshi(at index : Int) -> ResultData {
        let kan = kans[index % numOfKan]
        let shi = shis[index % numOfShi]
        let kanji = kan.kanji + shi.kanji
        // 「乙」は、干支の中では「おつ」ではなく「いつ」と読む
        let kanOn = kan.kanji == "乙" ? "いつ" : kan.on
        return (kanji : kanji,
                on : specialOns[kanji] ?? kanOn + shi.on,
                kun : kan.kun + shi.kun)
    }
    
    // 次の問題にする。同じ干支が続くと進んでいないように見えるので、直前の干支は除く
    func refresh() {
        index = (index + Int.random(in: 1..<MainData.numOfKanshi)) % MainData.numOfKanshi
    }

    // 西暦の年の干支が、allKanshi()の何番目か(西暦4年が甲子)
    static func kanshiIndex(year: Int) -> Int {
        return ((year - 4) % 60 + 60) % 60
    }
    
    // 現在の日時。テストで年を変えられるようにしてある
    static var now : () -> Date = { Date() }
    
    // 今年の西暦。端末の暦が和暦でも西暦で数える
    static var thisYear : Int {
        return Calendar(identifier: .gregorian).component(.year, from: now())
    }
    
    static var thisYearIndex : Int {
        return kanshiIndex(year: thisYear)
    }
    
    // その干支に当たる天正10年(1582年)から今年までの西暦。先の元号は分からないので未来は含めない
    static func years(kanshiIndex index : Int) -> [Int] {
        return (1582...max(1582, thisYear)).filter { kanshiIndex(year: $0) == index }
    }
    
    // 問題を今年の干支にする
    func setThisYear() {
        index = MainData.thisYearIndex
    }
    
    static func allKanshi() -> (kan:Array<ResultData>, shi:Array<ResultData>, kanshi:Array<ResultData>) {
        let kanshi = (0..<numOfKanshi).map { MainData.kanshi(at: $0) }
        return (kan:kans, shi:shis, kanshi:kanshi)
    }
    
}
