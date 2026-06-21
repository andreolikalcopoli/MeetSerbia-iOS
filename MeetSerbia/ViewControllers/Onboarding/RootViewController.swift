//
//  root.swift
//  MeetSerbia
//
//  Created by Nemanja Ducic on 10.3.23..
//

import Foundation
import UIKit
class RootViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        
        let myPageViewController = MyPageViewController()
        addChild(myPageViewController)
        view.addSubview(myPageViewController.view)
        myPageViewController.didMove(toParent: self)
    
    }
  
}
