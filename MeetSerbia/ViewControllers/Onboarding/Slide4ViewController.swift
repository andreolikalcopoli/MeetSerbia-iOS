//
//  Slide4ViewController.swift
//  MeetSerbia
//
//  Created by Nemanja Ducic on 25.7.24..
//

import Foundation
import UIKit
class Slide4ViewController:UIViewController{
    var index: Int = 0
    
    @IBOutlet weak var aboutLabel: UILabel!
    @IBOutlet weak var tvDesc: UITextView!
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        uiSetup()
        
    }
    private func uiSetup(){
        view.backgroundColor = UIColor(red: 255/255, green: 253/255, blue: 228/255, alpha: 1)
        let text = Utils().getAuthorDesctiption()
        aboutLabel.text = LocalizationManager.shared.localizeString(localizableString:"aboutText")

        tvDesc.text = text
        tvDesc.backgroundColor = UIColor(red: 255/255, green: 253/255, blue: 228/255, alpha: 1)
    }
}
