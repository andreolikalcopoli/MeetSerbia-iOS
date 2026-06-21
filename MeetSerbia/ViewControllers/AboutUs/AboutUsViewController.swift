//
//  AboutUsViewController.swift
//  mts Meet Serbia
//
//  Created by Nemanja Ducic on 5.11.24..
//

import Foundation
import UIKit
class AboutUsViewController:UIViewController{
    
    @IBOutlet weak var aboutUsTextView: UITextView!
    
    @IBOutlet weak var visitButton: UIButton!
    override func viewDidLoad() {
        super.viewDidLoad()
        DispatchQueue.main.async {
            self.hidesBottomBarWhenPushed = true

        }
        aboutUsTextView.text = Utils().getAbout()
        aboutUsTextView.isEditable = false
        visitButton.setCustomFont(title: LocalizationManager.shared.localizeString(localizableString: "visit_us").uppercased(), for: .normal)

        
    }
    
    @IBAction func vistUsClickled(_ sender: Any) {
        if let url = URL(string: "https://meetserbia.rs/)") {
               UIApplication.shared.open(url, options: [:], completionHandler: nil)
           }
    }
    
}
