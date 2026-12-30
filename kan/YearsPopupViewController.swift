//
//  YearsPopupViewController.swift
//  kan
//
//  干支に当たる年の一覧を和暦で、画面の中央にカードで表示する
//

import UIKit

class YearsPopupViewController: UIViewController {
    
    private let kanshi : MainData.ResultData
    private let years : [Int]
    private let card = UIView()
    private let scrollView = UIScrollView()
    
    init(kanshi : MainData.ResultData, years : [Int]) {
        self.kanshi = kanshi
        self.years = years
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .overFullScreen
        modalTransitionStyle = .crossDissolve
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = Theme.ink.withAlphaComponent(0.45)
        view.accessibilityViewIsModal = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(onTapOutside(_:)))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
        
        card.backgroundColor = .white
        card.layer.cornerRadius = 24
        card.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(card)
        
        let line = UIView()
        line.backgroundColor = Theme.border
        line.heightAnchor.constraint(equalToConstant: 1).isActive = true
        
        let closeButton = UIButton(type: .system)
        closeButton.setTitle("閉じる", for: .normal)
        closeButton.titleLabel?.font = Theme.mincho(17, bold: true)
        closeButton.tintColor = Theme.accent
        closeButton.heightAnchor.constraint(equalToConstant: 44).isActive = true
        closeButton.addTarget(self, action: #selector(close), for: .touchUpInside)
        
        // 横向きなどで高さが足りないときは、年の部分だけスクロールさせる
        let list = yearList()
        list.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(list)
        let listHeight = scrollView.heightAnchor.constraint(equalTo: list.heightAnchor)
        listHeight.priority = .defaultLow  // 見出しより先に縮める
        NSLayoutConstraint.activate([
            list.topAnchor.constraint(equalTo: scrollView.topAnchor),
            list.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            list.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            list.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            list.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            listHeight])
        
        let stack = UIStackView(arrangedSubviews: [
            label(kanshi.kanji, font: Theme.mincho(44, bold: true), color: Theme.accent),
            label("\(kanshi.on) / \(kanshi.kun)", font: Theme.mincho(16), color: Theme.subInk),
            line, scrollView, closeButton])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)
        
        let width = card.widthAnchor.constraint(equalTo: view.widthAnchor, constant: -48)
        width.priority = .defaultHigh
        NSLayoutConstraint.activate([
            card.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            card.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            width,
            card.widthAnchor.constraint(lessThanOrEqualToConstant: 320),
            card.topAnchor.constraint(greaterThanOrEqualTo: view.topAnchor, constant: 12),
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 22),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 18),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -18),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -8)])
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        scrollView.flashScrollIndicators()  // 続きがあるときに気づけるように
    }
    
    // 古い順に縦一列に並べる。今年は朱色にする
    private func yearList() -> UIView {
        let thisYear = MainData.thisYear
        let list = UIStackView()
        list.axis = .vertical
        list.alignment = .center
        list.spacing = 4
        for year in years {
            let name = Wareki.names(year: year).joined(separator: " / ")
            let yearLabel = label(name, font: Theme.mincho(18, bold: year == thisYear), color: year == thisYear ? .white : Theme.ink)
            yearLabel.heightAnchor.constraint(equalToConstant: 34).isActive = true
            if year == thisYear {
                yearLabel.widthAnchor.constraint(equalToConstant: 150).isActive = true
                yearLabel.backgroundColor = Theme.vermilion
                yearLabel.layer.cornerRadius = 17
                yearLabel.clipsToBounds = true
                yearLabel.accessibilityLabel = "\(name)、今年"
            }
            list.addArrangedSubview(yearLabel)
        }
        return list
    }
    
    private func label(_ text : String, font : UIFont, color : UIColor) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = font
        label.textColor = color
        label.textAlignment = .center
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.7
        return label
    }
    
    @objc private func onTapOutside(_ sender : UITapGestureRecognizer) {
        if !card.frame.contains(sender.location(in: view)) {
            close()
        }
    }
    
    @objc private func close() {
        dismiss(animated: true)
    }
    
    override func accessibilityPerformEscape() -> Bool {
        close()
        return true
    }
    
}
