//
//  PickerViewController.swift
//  mts Meet Serbia
//
//  Created by Nemanja Ducic on 22.10.24..
//

import Foundation
import UIKit
class PickerViewController:UIViewController {
    
    @IBOutlet weak var registerButton: UIButton!
    @IBOutlet weak var loginButton: UIButton!
    private var reg = true
    override func viewDidLoad() {
        super.viewDidLoad()
        registerButton.setCustomFont(title: LocalizationManager.shared.localizeString(localizableString:"register"), for: .normal)
        loginButton.setCustomFont(title: LocalizationManager.shared.localizeString(localizableString:"getLogin"), for: .normal)
        
    }
    
    @IBAction func loginButtonClick(_ sender: Any) {
        reg = false
        performSegue(withIdentifier: "next", sender: nil)

    }
    
    @IBAction func registerButtonClick(_ sender: Any) {
        reg = true
        performSegue(withIdentifier: "next", sender: nil)
    }
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "next" {
            if let viewController = segue.destination as? RegisterViewController {
                viewController.regFlag = reg
            }
        }
        
    }
}
