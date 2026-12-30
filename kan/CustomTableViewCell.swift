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
        card.layer.borderWidth = 1
        card.layer.borderColor = Theme.border.cgColor
        card.translatesAutoresizingMaskIntoConstraints = false
        contentView.insertSubview(card, at: 0)
        
        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor)])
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
