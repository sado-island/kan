//
//  TitleView.swift
//  kan
//
//  Created by 上山 新二 on 2018/03/02.
//  Copyright © 2018年 上山 新二. All rights reserved.
//

import UIKit

class TitleView: UIView {

    @IBOutlet weak var titleLabel: UILabel!
    private let background = TitleBackgroundView()
    
    override init(frame: CGRect){
        super.init(frame: frame)
        loadNib()
    }
    
    required init(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)!
        loadNib()
    }
    
    func loadNib(){
        let view = Bundle.main.loadNibNamed("TitleView", owner: self, options: nil)?.first as! UIView
        view.frame = self.bounds
        self.addSubview(view)
        
        backgroundColor = .clear
        insertSubview(background, at: 0)
        
        let title = Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ?? ""
        let text = NSMutableAttributedString(string: title, attributes: [
            .font: UIFont(name: "HiraMinProN-W6", size: 24) ?? UIFont.boldSystemFont(ofSize: 24),
            .foregroundColor: UIColor.white])
        // 字間を空ける。最後の文字に付けると中央からずれるので除く
        text.addAttribute(.kern, value: 10, range: NSRange(location: 0, length: max(0, text.length - 1)))
        titleLabel.attributedText = text
    }
    
    override func didMoveToSuperview() {
        super.didMoveToSuperview()
        guard let superview = superview else { return }
        // 地色をステータスバーの後ろ(画面の上端)まで広げる
        background.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            background.topAnchor.constraint(equalTo: superview.topAnchor),
            background.leadingAnchor.constraint(equalTo: leadingAnchor),
            background.trailingAnchor.constraint(equalTo: trailingAnchor),
            background.bottomAnchor.constraint(equalTo: bottomAnchor)])
    }

}

// アプリアイコンに合わせた藤色の地に、十二支の環を描く
private class TitleBackgroundView: UIView {
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        contentMode = .redraw
        layer.shadowColor = UIColor(red: 0x3A/255, green: 0x2A/255, blue: 0x66/255, alpha: 1).cgColor
        layer.shadowOpacity = 0.3
        layer.shadowRadius = 5
        layer.shadowOffset = CGSize(width: 0, height: 2)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        layer.shadowPath = UIBezierPath(rect: bounds).cgPath
    }
    
    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        
        let colors = [UIColor(red: 0x9D/255, green: 0x8A/255, blue: 0xDA/255, alpha: 1).cgColor,
                      UIColor(red: 0x55/255, green: 0x3E/255, blue: 0x9A/255, alpha: 1).cgColor]
        if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors as CFArray, locations: [0, 1]) {
            context.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: bounds.maxX, y: bounds.maxY), options: [])
        }
        
        // 右端から下へはみ出す環。1区画だけ朱色にする
        let center = CGPoint(x: bounds.maxX - 56, y: bounds.maxY + 14)
        let step = CGFloat.pi / 6
        for i in 0..<12 {
            let isMarked = i == 7
            let start = CGFloat(i) * step + 0.025
            let path = UIBezierPath(arcCenter: center, radius: isMarked ? 67 : 64,
                                    startAngle: start, endAngle: start + step - 0.05, clockwise: true)
            path.lineWidth = isMarked ? 16 : 10
            let color = isMarked ? UIColor(red: 0xF0/255, green: 0x5A/255, blue: 0x48/255, alpha: 1) : UIColor(white: 1, alpha: 0.24)
            color.setStroke()
            path.stroke()
        }
    }
    
}
