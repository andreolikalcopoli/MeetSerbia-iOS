//
//  VideoViewController.swift
//  MeetSerbia
//
//  Created by Nemanja Ducic on 25.7.24..
//

import Foundation
import UIKit
import AVFoundation


class VideoPlayerViewController: UIViewController {
    
    var player: AVPlayer!
    var playerLayer: AVPlayerLayer!
    
    var imageViews: [UIImageView] = []
    var cancelButton: UIButton!

    /// Set back to `true` to bring the sponsor screen back. When false this
    /// controller passes straight through to the tab bar; `displayInitialImages()`
    /// is left intact below.
    private let showsSponsorScreen = false

    private var didAdvance = false

    override func viewDidLoad() {
        super.viewDidLoad()

//        setupVideoPlayer()
//        setupCancelButton()
        if showsSponsorScreen {
            displayInitialImages()
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        guard !showsSponsorScreen, !didAdvance else { return }
        didAdvance = true
        performSegue(withIdentifier: "videoPlayed", sender: nil)
    }
    
    func setupVideoPlayer() {
        if let videoPath = Bundle.main.path(forResource: "promo", ofType: "mp4") {
            let videoURL = URL(fileURLWithPath: videoPath)
            player = AVPlayer(url: videoURL)
        } else {
            print("Video file not found")
            return
        }
        
        playerLayer = AVPlayerLayer(player: player)
        playerLayer.videoGravity = .resizeAspectFill
        playerLayer.isHidden = true // Hide initially
        view.layer.addSublayer(playerLayer)
        
        NotificationCenter.default.addObserver(self, selector: #selector(videoDidFinishPlaying), name: .AVPlayerItemDidPlayToEndTime, object: player.currentItem)
    }
    
    func setupCancelButton() {
        cancelButton = UIButton()
        cancelButton.setCustomFont(title: LocalizationManager.shared.localizeString(localizableString:"skipText"), for: .normal)
        cancelButton.addTarget(self, action: #selector(cancelButtonTapped), for: .touchUpInside)
        cancelButton.translatesAutoresizingMaskIntoConstraints = false
        cancelButton.backgroundColor = Constants.defaultColor
        cancelButton.layer.cornerRadius = 10
    
        cancelButton.setTitleColor(.white, for: .normal)
        cancelButton.isHidden = true // Hide initially
        cancelButton.tag = 100
        
        view.addSubview(cancelButton)
        
        NSLayoutConstraint.activate([
            cancelButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            cancelButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            cancelButton.widthAnchor.constraint(equalToConstant: 100),
            cancelButton.heightAnchor.constraint(equalToConstant: 42)
        ])
    }
    
    func displayInitialImages() {
        let imageNames = ["triglav_sponsor", "nr_tara", "Merkur","mondo_sponsor"]
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.distribution = .fillEqually
        stackView.spacing = 20
        stackView.backgroundColor = .white
        stackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stackView)
        
        for (index, imageName) in imageNames.enumerated() {
            let imageView = UIImageView(image: UIImage(named: imageName))
            imageView.contentMode = .scaleAspectFit
            imageView.isUserInteractionEnabled = true
            imageView.translatesAutoresizingMaskIntoConstraints = false
            imageView.tag = index // Assign a unique tag to each image view
            
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(imageTapped(_:)))
            imageView.addGestureRecognizer(tapGesture)
            
            stackView.addArrangedSubview(imageView)
            imageViews.append(imageView)
        }

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20)
        ])
        
        // Delay of 3 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            self.imageViews.forEach { $0.removeFromSuperview() }
//            stackView.removeFromSuperview()
//            self.playVideo()
            DispatchQueue.main.async {
                self.performSegue(withIdentifier: "videoPlayed", sender: nil)
            }
        }
    }
    @objc func imageTapped(_ sender: UITapGestureRecognizer) {
        if let tappedImageView = sender.view as? UIImageView {
            print("Image tapped at index: \(tappedImageView.tag)")
            // Print a unique message for each image view based on its index
            switch tappedImageView.tag {
            case 0:
                openLinkInBrowser(urlString: "https://www.triglav.rs")

            case 1:
                openLinkInBrowser(urlString: "https://nptara.rs/")

            case 2:
                openLinkInBrowser(urlString: "https://www.vrnjackabanjamerkur.com/pansioni/")

            default:
                openLinkInBrowser(urlString: "http://www.mondocolori.com/")
            }
        }
    }
    func openLinkInBrowser(urlString: String) {
        if let url = URL(string: urlString), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        } else {
            print("Invalid URL or unable to open the link.")
        }
    }
    func playVideo() {
        guard let playerItem = player.currentItem else { return }
        
        let startTime = CMTime(seconds: 3, preferredTimescale: 1) // 3 seconds
        playerItem.seek(to: startTime, toleranceBefore: .zero, toleranceAfter: .zero) { [weak self] _ in
            guard let self = self else { return }
            self.playerLayer.isHidden = false
            self.cancelButton.isHidden = false
            self.player.play()
            self.view.backgroundColor = .black
        }
    }
    
    @objc func videoDidFinishPlaying(notification: Notification) {

        DispatchQueue.main.async {
            self.performSegue(withIdentifier: "videoPlayed", sender: nil)
        }
    }
    
    @objc func cancelButtonTapped() {

        DispatchQueue.main.async {
            let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "tab") as! TabBarMainController
            self.present(vc, animated: true)
        }
    }
    
    override var prefersStatusBarHidden: Bool {
        return true
    }
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .all
    }
    
    override var shouldAutorotate: Bool {
        return true
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
//        layoutPlayerLayer()
    }
    
//    private func layoutPlayerLayer() {
//        let isLandscape = UIDevice.current.orientation.isLandscape
//        
//        if isLandscape {
//            // Fullscreen in landscape
//            playerLayer.frame = view.bounds
//        } else {
//            // Preserve aspect ratio in portrait
//            let videoHeight = view.bounds.width * 9 / 16
//            playerLayer.frame = CGRect(x: 0, y: (view.bounds.height - videoHeight) / 2, width: view.bounds.width, height: videoHeight)
//        }
//    }
    
 
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(true)
        NotificationCenter.default.removeObserver(self)
//        player.pause()
//        player = nil
    }
}
