//
//  gg.swift
//  MeetSerbia
//
//  Created by Nemanja Ducic on 10.3.23..
//

import Foundation
import UIKit
class Slide3ViewController: UIViewController {
    
    @IBOutlet weak var triglavImg: UIImageView!
    
    @IBOutlet weak var mondoImg: UIImageView!
    @IBOutlet weak var merukImg: UIImageView!
    @IBOutlet weak var puteviImg: UIImageView!
    var index: Int = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initSetup()
        
    }
    private func initSetup() {
           // Set up tap gestures for each image view
           setupTapGesture(for: triglavImg, urlString: "https://www.triglav.rs")
           setupTapGesture(for: mondoImg, urlString: "http://www.mondocolori.com/")
           setupTapGesture(for: merukImg, urlString: "https://www.vrnjackabanjamerkur.com/pansioni/")
           setupTapGesture(for: puteviImg, urlString: "https://nptara.rs/")
       }
    private func setupTapGesture(for imageView: UIImageView, urlString: String) {
           imageView.isUserInteractionEnabled = true
           let tapGesture = UITapGestureRecognizer(target: self, action: #selector(imageTapped(_:)))
           imageView.addGestureRecognizer(tapGesture)
           imageView.accessibilityHint = urlString // Store the URL in accessibilityHint for easy access
       }
    @objc private func imageTapped(_ sender: UITapGestureRecognizer) {
        if let imageView = sender.view as? UIImageView, let urlString = imageView.accessibilityHint {
            openLinkInBrowser(urlString: urlString)
        }
    }
        private func openLinkInBrowser(urlString: String) {
             if let url = URL(string: urlString), UIApplication.shared.canOpenURL(url) {
                 UIApplication.shared.open(url, options: [:], completionHandler: nil)
             } else {
                 print("Invalid URL or unable to open the link.")
             }
         }
}
