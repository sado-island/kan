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
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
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
