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

    /// The splash advances once the logo GIF has played through exactly once
    /// *and* the data check has finished — whichever finishes last wins, so a
    /// slow fetch is never cut short and a cached launch still shows one loop.
    private var didFinishGif = false
    private var didFinishLoading = false
    private var didAdvance = false

    override func viewDidLoad() {
        super.viewDidLoad()

        uiSetup()
    }

    private func advanceIfReady() {
        guard didFinishGif, didFinishLoading, !didAdvance else { return }

        didAdvance = true
        performSegue(withIdentifier: "gifLooped", sender: nil)
    }

    private func uiSetup(){
        imageLogo.layer.cornerRadius = 10

        animtedImageView.delegate = self
        do {
            let gif = try UIImage(gifName: "logogif.gif")
            self.animtedImageView.setGifImage(gif, loopCount: 1)
            self.checkAndTrigger()
        } catch {
            print(error)
            // The GIF will never report back, so don't gate the transition on it.
            didFinishGif = true
            checkAndTrigger()
        }
    }
}

extension LaunchScreenViewController: SwiftyGifDelegate {

    func gifDidStop(sender: UIImageView) {
        didFinishGif = true
        advanceIfReady()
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
                self.didFinishLoading = true
                self.advanceIfReady()
            }
        }
    }
}
