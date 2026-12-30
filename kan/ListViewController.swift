//
//  ListViewController.swift
//  kan
//
//  Created by 上山 新二 on 2018/02/22.
//  Copyright © 2018年 上山 新二. All rights reserved.
//

import UIKit

class ListViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    
    @IBOutlet weak var tableView: UITableView!
    
    var listData : Array<MainData.ResultData>! = nil
    var cellIdentifier : String! = nil
    var showsYearsOnTap = false  // 行をタップしたら該当する和暦の年を表示する(干支の一覧用)
    
    private var hasScrolledToThisYear = false
    
    // 今年の行。干支(60)・十干(10)・十二支(12)のどれも、60年周期の番号を件数で割った余りになる
    private var thisYearRow : Int {
        return MainData.thisYearIndex % listData.count
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        tableView.delegate = self
        tableView.dataSource = self
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.rowHeight = 60
        tableView.contentInset = UIEdgeInsets(top: 10, left: 0, bottom: 10, right: 0)
        
        NotificationCenter.default.addObserver(self, selector: #selector(dateDidChange),
                                               name: UIApplication.significantTimeChangeNotification, object: nil)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // 最初に開いたときだけ、今年の行を中央に出す
        if !hasScrolledToThisYear, tableView.bounds.height > 0 {
            hasScrolledToThisYear = true
            tableView.layoutIfNeeded()
            tableView.scrollToRow(at: IndexPath(row: thisYearRow, section: 0), at: .middle, animated: false)
        }
    }
    
    // 開いたまま年が変わったとき
    @objc private func dateDidChange() {
        tableView.reloadData()
    }

    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let newCell = tableView.dequeueReusableCell(withIdentifier: cellIdentifier, for: indexPath) as! CustomTableViewCell
        newCell.setLabels(kanji: listData[indexPath.row].kanji,
                          on: listData[indexPath.row].on,
                          kun: listData[indexPath.row].kun)
        newCell.isTappable = showsYearsOnTap
        newCell.isThisYear = indexPath.row == thisYearRow
        return newCell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: false)
        guard showsYearsOnTap, presentedViewController == nil else { return }
        let popup = YearsPopupViewController(kanshi: listData[indexPath.row],
                                             years: MainData.years(kanshiIndex: indexPath.row))
        present(popup, animated: true)
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return listData.count;
    }

}
