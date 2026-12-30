//
//  Theme.swift
//  kan
//
//  画面全体で使う色と部品
//

import UIKit

enum Theme {
    static let accent = UIColor(red: 0x6A/255, green: 0x4F/255, blue: 0xB8/255, alpha: 1)
    static let ink = UIColor(red: 0x2E/255, green: 0x27/255, blue: 0x42/255, alpha: 1)
    static let subInk = UIColor(red: 0x6E/255, green: 0x66/255, blue: 0x85/255, alpha: 1)
    static let vermilion = UIColor(red: 0xD9/255, green: 0x3E/255, blue: 0x2E/255, alpha: 1)
    static let border = UIColor(red: 0xDD/255, green: 0xD5/255, blue: 0xF0/255, alpha: 1)
    
    static func mincho(_ size: CGFloat, bold: Bool = false) -> UIFont {
        return UIFont(name: bold ? "HiraMinProN-W6" : "HiraMinProN-W3", size: size) ?? UIFont.systemFont(ofSize: size)
    }
}

// 淡い藤色の地に、十二支の環をうっすら描いた背景
class BackdropView: UIView {
    
    override func awakeFromNib() {
        super.awakeFromNib()
        isUserInteractionEnabled = false
        contentMode = .redraw
    }
    
    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        
        let colors = [UIColor(red: 0xFA/255, green: 0xF8/255, blue: 0xFE/255, alpha: 1).cgColor,
                      UIColor(red: 0xE0/255, green: 0xD7/255, blue: 0xF2/255, alpha: 1).cgColor]
        if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors as CFArray, locations: [0, 1]) {
            context.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: bounds.maxX, y: bounds.maxY), options: [])
        }
        
        let radius = min(bounds.width, bounds.height) * 0.46
        let center = CGPoint(x: bounds.width * 0.2, y: bounds.height * 0.72)
        let step = CGFloat.pi / 6
        UIColor(white: 1, alpha: 0.5).setStroke()
        for i in 0..<12 {
            let start = CGFloat(i) * step + 0.015
            let path = UIBezierPath(arcCenter: center, radius: radius, startAngle: start, endAngle: start + step - 0.03, clockwise: true)
            path.lineWidth = radius * 0.13
            path.stroke()
        }
    }
    
}

// 影の付いた角丸の白いカード
class CardView: UIView {
    
    override func awakeFromNib() {
        super.awakeFromNib()
        backgroundColor = .white
        layer.cornerRadius = 24
        layer.shadowColor = UIColor(red: 0x3A/255, green: 0x2A/255, blue: 0x66/255, alpha: 1).cgColor
        layer.shadowOpacity = 0.14
        layer.shadowRadius = 16
        layer.shadowOffset = CGSize(width: 0, height: 6)
    }
    
}

// Aboutのカード。白から淡い藤色へのグラデーションに、細い枠を付ける
class PaperCardView: CardView {
    
    override func awakeFromNib() {
        super.awakeFromNib()
        backgroundColor = .clear
        isOpaque = false
        contentMode = .redraw
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        layer.shadowPath = UIBezierPath(roundedRect: bounds, cornerRadius: layer.cornerRadius).cgPath
    }
    
    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        let paper = UIColor(red: 0xF0/255, green: 0xE8/255, blue: 0xFB/255, alpha: 1)
        
        context.saveGState()
        UIBezierPath(roundedRect: bounds, cornerRadius: layer.cornerRadius).addClip()
        if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: [UIColor.white.cgColor, paper.cgColor] as CFArray, locations: [0, 1]) {
            context.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: 0, y: bounds.maxY), options: [])
        }
        context.restoreGState()
        
        // 内側の細い枠
        let frame = UIBezierPath(roundedRect: bounds.insetBy(dx: 7, dy: 7), cornerRadius: layer.cornerRadius - 7)
        Theme.accent.withAlphaComponent(0.28).setStroke()
        frame.lineWidth = 1
        frame.stroke()
    }
    
}

// 花札の「松に鶴」をイメージした札の絵。横向きのiPhoneのように高さが足りないときは隠す
class CraneView: UIImageView {
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        isHidden = traitCollection.verticalSizeClass == .compact
    }
    
}
