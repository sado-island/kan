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
    
    fileprivate var kan : ResultData!
    fileprivate var shi : ResultData!
    
    var kanshi : ResultData {
        get {
            return (kanji : kan.kanji + shi.kanji,
                    on : kan.on + shi.on,
                    kun :kan.kun + shi.kun)
        }
    }
    
    init() {
        self.refresh()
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
    
    func refresh() {
        let kanIndex =  Int(arc4random_uniform(UInt32(MainData.numOfKan)))
        var shiIndex : Int = 0
        while (true) {
            shiIndex = Int(arc4random_uniform(UInt32(MainData.numOfShi)))
            if kanIndex % 2 == shiIndex % 2 {
                break;
            }
        }
        kan = (kanji : MainData.kans[kanIndex].kanji,
               on : MainData.kans[kanIndex].on,
               kun : MainData.kans[kanIndex].kun)
        shi = (kanji : MainData.shis[shiIndex].kanji,
               on : MainData.shis[shiIndex].on,
               kun : MainData.shis[shiIndex].kun)
    }

    // 西暦の年の干支が、allKanshi()の何番目か(西暦4年が甲子)
    static func kanshiIndex(year: Int) -> Int {
        return ((year - 4) % 60 + 60) % 60
    }
    
    // 今年の西暦。端末の暦が和暦でも西暦で数える
    static var thisYear : Int {
        return Calendar(identifier: .gregorian).component(.year, from: Date())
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
        let index = MainData.thisYearIndex
        kan = MainData.kans[index % MainData.numOfKan]
        shi = MainData.shis[index % MainData.numOfShi]
    }
    
    static func allKanshi() -> (kan:Array<ResultData>, shi:Array<ResultData>, kanshi:Array<ResultData>) {
        
        var kanshi : Array<ResultData> = []
        for i in 0..<60 { // 10と12の最小公倍数
            let kanTuple = MainData.kans[i % numOfKan]
            let shiTuple = MainData.shis[i % numOfShi]
            let kanshiTuple = (kanji : kanTuple.kanji + shiTuple.kanji,
                               on: kanTuple.on + shiTuple.on,
                               kun: kanTuple.kun + shiTuple.kun)
            kanshi.append(kanshiTuple)
        }
        return (kan:kans, shi:shis, kanshi:kanshi)
    }
    
}
