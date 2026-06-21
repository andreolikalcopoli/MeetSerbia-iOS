//
//  ResetPasswordViewController.swift
//  MeetSerbia
//
//  Created by Nemanja Ducic on 29.12.23..
//

import Foundation
import UIKit
import FirebaseAuth


class ResetPasswordViewController:UIViewController{
    
    @IBOutlet weak var emailTF: UITextField!
    @IBOutlet weak var descriptionLabel: UILabel!
    var originalResetButtonY: CGFloat?

    @IBOutlet weak var resetButton: UIButton!
    override func viewDidLoad() {
        super.viewDidLoad()
        initSetup()
    }
    private func initSetup(){
        
        if Constants().userDefLangugaeKey == "sr-Latn"{
            descriptionLabel.text = Constants().descriptionPassResetArray[1]
            resetButton.setCustomFont(title: Constants().changePassArray[1], for: .normal)

        } else if Constants().userDefLangugaeKey == "en"{
            descriptionLabel.text = Constants().descriptionPassResetArray[2]
            resetButton.setCustomFont(title: Constants().changePassArray[2], for: .normal)


        } else {
            descriptionLabel.text = Constants().descriptionPassResetArray[0]
            resetButton.setCustomFont(title: Constants().changePassArray[0], for: .normal)
            
        }
        // Register notifications
            NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow(_:)), name: UIResponder.keyboardWillShowNotification, object: nil)
            NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(_:)), name: UIResponder.keyboardWillHideNotification, object: nil)
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))

        view.addGestureRecognizer(tapGesture)
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    @objc func keyboardWillShow(_ notification: Notification) {
        DispatchQueue.main.async {
            self.resetButton.transform = CGAffineTransform(translationX: 0, y: -400)
        }
    }

    @objc func keyboardWillHide(_ notification: Notification) {
        DispatchQueue.main.async {
            self.resetButton.transform = .identity
        }
    }
    
    deinit{
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    @IBAction func resetButtonTapped(_ sender: Any) {
        guard let email = emailTF.text, !email.isEmpty else {
            if Constants().userDefLangugaeKey == "sr-Latn"{
                showAlert(message: Constants().emptyMSGArray[1])

            } else if Constants().userDefLangugaeKey == "en"{
                showAlert(message: Constants().emptyMSGArray[2])


            } else {
                showAlert(message: Constants().emptyMSGArray[0])

            }
              
                  return
              }

        checkIfUserExistsAndSendResetEmail(email: email)
    }
    
    func showAlert(message: String) {
            let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
            present(alert, animated: true, completion: nil)
        }
    
    @IBAction func backButton(_ sender: Any) {
        self.dismiss(animated: true)
    }
    
    func checkIfUserExistsAndSendResetEmail(email: String) {
        let auth = Auth.auth()

        auth.fetchSignInMethods(forEmail: email) { (signInMethods, error) in
            if let error = error {
                if Constants().userDefLangugaeKey == "sr-Latn"{
                    self.showAlert(message: Constants().errMSGArray[1])

                } else if Constants().userDefLangugaeKey == "en"{
                    self.showAlert(message: Constants().errMSGArray[2])


                } else {
                    self.showAlert(message: Constants().errMSGArray[0])

                }
                return
            }

            if let signInMethods = signInMethods, !signInMethods.isEmpty {
                auth.sendPasswordReset(withEmail: email) { (error) in
                    if let error = error {
                        if Constants().userDefLangugaeKey == "sr-Latn"{
                            self.showAlert(message: Constants().errMSGArray[1])

                        } else if Constants().userDefLangugaeKey == "en"{
                            self.showAlert(message: Constants().errMSGArray[2])


                        } else {
                            self.showAlert(message: Constants().errMSGArray[0])

                        }
                    } else {
                        if Constants().userDefLangugaeKey == "sr-Latn"{
                            self.showAlert(message: Constants().succMSGArray[1])

                        } else if Constants().userDefLangugaeKey == "en"{
                            self.showAlert(message: Constants().succMSGArray[2])


                        } else {
                            self.showAlert(message: Constants().succMSGArray[0])

                        }
                    }
                }
            } else {
                // User does not exist
                self.showAlert(message: LocalizationManager.shared.localizeString(localizableString: "invalidEmail"))
            }
        }
    }
    
}
