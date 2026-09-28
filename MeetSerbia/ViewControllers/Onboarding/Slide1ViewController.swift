//
//  OnboardingViewController.swift
//  MeetSerbia
//
//  Created by Nemanja Ducic on 10.3.23..
//

import Foundation
import UIKit
import SwiftyGif

class Slide1ViewController: UIViewController, PageViewDelegate {
    @IBOutlet weak var imageLogogif: UIImageView!

    private let minimumDisplayTime: TimeInterval = 2.0
    private var appearedAt: Date?

    func updatePageViewController() {
        // NO-OP
    }

    var index: Int = 0

    override func viewDidLoad() {
        super.viewDidLoad()

        if let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "onbord") as? OnboardingViewControllerMain {
            vc.nDelegate = self
        }

        uiSetup()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        appearedAt = Date()
    }

    /// Poziva prelazak na sledeći ekran, ali tek kada je slide bio vidljiv bar 2s.
    /// Umesto direktnog poziva navigacije, pozovi ovu metodu.
    func proceedRespectingMinimumTime(_ action: @escaping () -> Void) {
        let elapsed = Date().timeIntervalSince(appearedAt ?? Date())
        let remaining = minimumDisplayTime - elapsed

        if remaining <= 0 {
            action()
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + remaining) {
                action()
            }
        }
    }

    private func uiSetup() {
        do {
            let gif = try UIImage(gifName: "logogif.gif")
            self.imageLogogif.setGifImage(gif, loopCount: -1) // Will loop forever
        } catch {
            print(error)
        }

        view.backgroundColor = UIColor(red: 255/255, green: 253/255, blue: 228/255, alpha: 1)
    }
}
