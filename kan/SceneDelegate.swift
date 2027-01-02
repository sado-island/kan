//
//  SceneDelegate.swift
//  kan
//
//  iOS 13以降の画面の管理。画面はInfo.plistの指定でMain.storyboardから作られる。
//  iOS 12ではAppDelegateのwindowが使われる
//

import UIKit

@available(iOS 13.0, *)
class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    
    var window: UIWindow?
    
}
