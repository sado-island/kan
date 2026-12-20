//
//  TabBarController.swift
//  kan
//
//  Created by 上山 新二 on 2018/03/01.
//  Copyright © 2018年 上山 新二. All rights reserved.
//

import UIKit

class TabBarController: UITabBarController {
    
    enum VCIndexes : Int {
        case KANSHI = 1
        case KAN = 2
        case SHI = 3
    }

    override func viewDidLoad() {
        
        super.viewDidLoad()
        
        let data = MainData.allKanshi()

        let kanshiIndex = VCIndexes.KANSHI.rawValue
        let kanIndex = VCIndexes.KAN.rawValue
        let shiIndex = VCIndexes.SHI.rawValue

        let kanshiListViewController : ListViewController = self.viewControllers![kanshiIndex] as! ListViewController
        let kanListViewController : ListViewController = self.viewControllers![kanIndex] as! ListViewController
        let shiListViewController : ListViewController = self.viewControllers![shiIndex] as! ListViewController
        
        // "cell"は、干支・十干・十二支で別のデザインにするかもしれないので分けておく
        kanshiListViewController.listData = data.kanshi
        kanshiListViewController.cellIdentifier = "cell"
        
        kanListViewController.listData = data.kan
        kanListViewController.cellIdentifier = "cell"
        
        shiListViewController.listData = data.shi
        shiListViewController.cellIdentifier = "cell"
        
    }

    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()

    }

}
