//
//  MainView.swift
//  kan
//
//  Created by 上山 新二 on 2018/02/22.
//  Copyright © 2018年 上山 新二. All rights reserved.
//

import UIKit

class MainView: UIView {

    @IBOutlet weak var kanjiLabel: UILabel!
    @IBOutlet weak var answerLabel: UILabel!
    @IBOutlet weak var tapAnywhereLabel: UILabel!
    
    func showData(kanji : String?, on : String?, kun : String?) {
        
        if (kanji != nil) {
            kanjiLabel.text = kanji
        }
        
        let answerText = (on == nil || kun == nil) ? "" : String(format: "%@ / %@", on!, kun!)
        answerLabel.text = answerText

    }
    
    func hideTapAnywhereLabel() {
        tapAnywhereLabel.isHidden = true
    }

}
