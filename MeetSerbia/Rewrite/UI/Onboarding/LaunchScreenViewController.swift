//
//  LaunchScreenViewController.swift
//  MeetSerbia
//
//  Created by Nemanja Ducic on 10.10.23..
//

import Foundation
import UIKit
import SwiftyGif

class LaunchScreenViewController:UIViewController{
    @IBOutlet weak var animtedImageView: UIImageView!
    @IBOutlet weak var imageLogo: UIImageView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        uiSetup()
    }
    
    private func uiSetup(){
        imageLogo.layer.cornerRadius = 10
        
        animtedImageView.delegate = self
        do {
            let gif = try UIImage(gifName: "logogif.gif")
            self.animtedImageView.setGifImage(gif, loopCount: -1)
            self.checkAndTrigger()
        } catch {
            print(error)
        }
    }
}

extension LaunchScreenViewController: SwiftyGifDelegate {
    
    func gifDidStop(sender: UIImageView) {
        // Optional: you could trigger transition here too
    }

    func checkAndTrigger() {
        Task {
            let shouldRefresh =
                !UserDefaultsManager.hasCachedLocations() ||
                UserDefaultsManager.entryCounter % 5 == 0

            if shouldRefresh {
                await LocalManager.shared.fetchAllData()

                let locations = LocalManager.shared.allLocations
                UserDefaultsManager.setCachedLocations(locations)
            }

            UserDefaultsManager.entryCounter += 1

            DispatchQueue.main.async {
                self.performSegue(withIdentifier: "gifLooped", sender: nil)
            }
        }
    }
}

