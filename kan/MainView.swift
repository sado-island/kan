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
    
    @IBOutlet weak var cardView: UIView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        kanjiLabel.font = Theme.mincho(88, bold: true)
        kanjiLabel.textColor = Theme.ink
        answerLabel.font = Theme.mincho(24)
        answerLabel.textColor = Theme.accent
        // 甲子のように読みが長いときは、カードに収まるように縮める
        answerLabel.adjustsFontSizeToFitWidth = true
        answerLabel.minimumScaleFactor = 0.5
        tapAnywhereLabel.font = Theme.mincho(16)
        tapAnywhereLabel.textColor = Theme.subInk
    }
    
    func showData(kanji : String?, on : String?, kun : String?) {
        
        // 問題と答えをふわっと切り替える
        if window != nil {
            UIView.transition(with: cardView, duration: 0.2, options: [.transitionCrossDissolve, .allowUserInteraction], animations: nil)
        }
        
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
