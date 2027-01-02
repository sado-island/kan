//
//  ViewController.swift
//  kan
//
//  Created by 上山 新二 on 2018/02/22.
//  Copyright © 2018年 上山 新二. All rights reserved.
//

import UIKit

class ViewController: UIViewController {
    
    @IBOutlet var mainView: MainView!
    
    var state = State.STATE_Q
    let data = MainData()
    private var shownYear = 0  // 最後に「今年の干支」を問題にした年
    
    enum State {
        case STATE_Q
        case STATE_A
        
        mutating func toggle() {
            self = (self == State.STATE_A) ? State.STATE_Q : State.STATE_A
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        showThisYear()
        NotificationCenter.default.addObserver(self, selector: #selector(showThisYearIfYearChanged),
                                               name: UIApplication.willEnterForegroundNotification, object: nil)
        // 開いたまま年が変わったとき
        NotificationCenter.default.addObserver(self, selector: #selector(showThisYearIfYearChanged),
                                               name: UIApplication.significantTimeChangeNotification, object: nil)
    }
    
    // 練習の続きのままにする。年が変わっていたら、新しい年の干支を問題にする
    @objc private func showThisYearIfYearChanged() {
        if shownYear != MainData.thisYear {
            showThisYear()
        }
    }
    
    // 起動時は、今年の干支を問題にする
    private func showThisYear() {
        shownYear = MainData.thisYear
        data.setThisYear()
        state = .STATE_Q
        mainView.showData(kanji: data.kanshi.kanji, on: nil, kun: nil)
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
    }
    
    @IBAction func onTap(_ sender: UITapGestureRecognizer) {
        
        switch state {
        case .STATE_A:
            data.refresh()
            mainView.showData(kanji: data.kanshi.kanji, on : nil, kun : nil)
        case .STATE_Q:
            mainView.showData(kanji: nil, on : data.kanshi.on, kun : data.kanshi.kun)
        }
        mainView.hideTapAnywhereLabel()
        state.toggle()
        
    }
}
