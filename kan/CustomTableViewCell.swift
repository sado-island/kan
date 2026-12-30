//
//  CustomTableViewCell.swift
//  kan
//
//  Created by 上山 新二 on 2018/02/22.
//  Copyright © 2018年 上山 新二. All rights reserved.
//

import UIKit

class CustomTableViewCell: UITableViewCell {

    @IBOutlet weak var kanjiLabel: UILabel!
    @IBOutlet weak var onLabel: UILabel!
    @IBOutlet weak var kunLabel: UILabel!
    
    private let card = UIView()
    private let badge = UILabel()
    
    // 今年の干支の行を、朱色の枠と「今年」のバッジで示す
    var isThisYear = false {
        didSet {
            badge.isHidden = !isThisYear
            card.layer.borderWidth = isThisYear ? 2 : 1
            card.layer.borderColor = (isThisYear ? Theme.vermilion : Theme.border).cgColor
        }
    }
    
    var isTappable = false {
        didSet {
            accessibilityTraits = isTappable ? .button : .none
        }
    }
    
    // 押している間だけ色を付ける
    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        super.setHighlighted(highlighted, animated: animated)
        card.backgroundColor = highlighted && isTappable ? Theme.border : .white
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        kanjiLabel.font = Theme.mincho(22, bold: true)
        kanjiLabel.textColor = Theme.accent
        onLabel.font = Theme.mincho(17)
        onLabel.textColor = Theme.ink
        kunLabel.font = Theme.mincho(17)
        kunLabel.textColor = Theme.subInk
        
        // 1行ごとの角丸のカード
        card.backgroundColor = .white
        card.layer.cornerRadius = 14
        card.translatesAutoresizingMaskIntoConstraints = false
        contentView.insertSubview(card, at: 0)
        
        badge.text = "今年"
        badge.font = UIFont.boldSystemFont(ofSize: 11)
        badge.textColor = .white
        badge.textAlignment = .center
        badge.backgroundColor = Theme.vermilion
        badge.layer.cornerRadius = 9
        badge.clipsToBounds = true
        badge.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(badge)
        
        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            badge.topAnchor.constraint(equalTo: contentView.topAnchor),
            badge.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -14),
            badge.widthAnchor.constraint(equalToConstant: 40),
            badge.heightAnchor.constraint(equalToConstant: 18)])
        isThisYear = false
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    func setLabels(kanji : String, on : String, kun : String) {
        kanjiLabel.text = kanji
        onLabel.text = on
        kunLabel.text = kun
    }

}
