//
//  PreviewImageViewController.swift
//  MeetSerbia
//
//  Created by Nemanja Ducic on 13.6.23..
//

import Foundation
import UIKit
import Kingfisher
import ImageScrollView

class PreviewImageViewController: UIViewController, UIScrollViewDelegate {
    
    @IBOutlet weak var scroll: ImageScrollView!

    var setImage: UIImage?
    var imagesArray = [String]()
    var num = 0
    var araayOfImages = [UIImage]()
    
    let buttonLeft = UIButton(type: .custom)
    let buttonRight = UIButton(type: .custom)
    private let customBackButton = UIButton(type: .system)
    
    var landscapeConstraints: [NSLayoutConstraint] = []
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return [.landscape, .landscapeRight, .landscapeLeft]
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        scroll.setup()
        scroll.imageScrollViewDelegate = self
        
        if let setImage {
            scroll.display(image: setImage)
        }
        
        setupSwipeGestures()
        setupSideButtons()
        setupBackButton()
    }
    
    private func setupSwipeGestures() {
        let swipeLeftGesture = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipeLeft))
        swipeLeftGesture.direction = .left
        scroll.addGestureRecognizer(swipeLeftGesture)
        
        let swipeRightGesture = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipeRight))
        swipeRightGesture.direction = .right
        scroll.addGestureRecognizer(swipeRightGesture)
    }
    
    private func setupSideButtons() {
        buttonLeft.setTitle("", for: .normal)
        buttonLeft.setTitleColor(.white, for: .normal)
        buttonLeft.backgroundColor = .clear
        buttonLeft.translatesAutoresizingMaskIntoConstraints = false
        buttonLeft.setImage(UIImage(systemName: "chevron.backward"), for: .normal)
        
        buttonRight.setTitle("", for: .normal)
        buttonRight.setTitleColor(.white, for: .normal)
        buttonRight.backgroundColor = .clear
        buttonRight.translatesAutoresizingMaskIntoConstraints = false
        buttonRight.setImage(UIImage(systemName: "chevron.forward"), for: .normal)
        
        buttonRight.addTarget(self, action: #selector(handleSwipeRight), for: .touchUpInside)
        buttonLeft.addTarget(self, action: #selector(handleSwipeLeft), for: .touchUpInside)
        
        buttonLeft.tintColor = .white
        buttonRight.tintColor = .white
        
        view.addSubview(buttonRight)
        view.addSubview(buttonLeft)
        
        buttonLeft.imageView?.contentMode = .scaleAspectFit
        buttonRight.imageView?.contentMode = .scaleAspectFit
        
        var config = UIButton.Configuration.filled()
        config.imagePadding = 40
        config.baseBackgroundColor = .clear
        config.baseForegroundColor = .white
        
        buttonRight.configuration = config
        buttonLeft.configuration = config
        
        NSLayoutConstraint.activate([
            buttonLeft.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            buttonLeft.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            buttonLeft.widthAnchor.constraint(equalToConstant: 60),
            buttonLeft.heightAnchor.constraint(equalToConstant: 60),
            
            buttonRight.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            buttonRight.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            buttonRight.widthAnchor.constraint(equalToConstant: 60),
            buttonRight.heightAnchor.constraint(equalToConstant: 60)
        ])
        
        if araayOfImages.count == 1 {
            buttonRight.isHidden = true
            buttonLeft.isHidden = true
        } else {
            buttonLeft.isHidden = true
        }
    }
    
    private func setupBackButton() {
        customBackButton.translatesAutoresizingMaskIntoConstraints = false
        customBackButton.backgroundColor = UIColor.black.withAlphaComponent(0.45)
        customBackButton.tintColor = .white
        customBackButton.layer.cornerRadius = 22
        customBackButton.clipsToBounds = true
        
        customBackButton.setImage(
            UIImage(systemName: "chevron.left"),
            for: .normal
        )
        
        customBackButton.addTarget(
            self,
            action: #selector(backButtonTapped),
            for: .touchUpInside
        )
        
        view.addSubview(customBackButton)
        
        NSLayoutConstraint.activate([
            customBackButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            customBackButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            customBackButton.widthAnchor.constraint(equalToConstant: 44),
            customBackButton.heightAnchor.constraint(equalToConstant: 44)
        ])
        
        view.bringSubviewToFront(customBackButton)
    }
    
    @objc private func backButtonTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc func handleSwipeLeft() {
        if num > 0 {
            num -= 1
            scroll.display(image: araayOfImages[num])
            buttonLeft.isHidden = false
            buttonRight.isHidden = false
        } else {
            buttonRight.isHidden = false
            buttonLeft.isHidden = true
        }
        
        if num == 0 {
            buttonLeft.isHidden = true
        }
    }

    @objc func handleSwipeRight() {
        if num < araayOfImages.count - 1 {
            num += 1
            scroll.display(image: araayOfImages[num])
            buttonRight.isHidden = false
            buttonLeft.isHidden = false
        } else {
            buttonLeft.isHidden = false
            buttonRight.isHidden = true
        }
        
        if num == araayOfImages.count - 1 {
            buttonRight.isHidden = true
        }
    }
}

extension PreviewImageViewController: ImageScrollViewDelegate {
    
    func imageScrollViewDidChangeOrientation(imageScrollView: ImageScrollView) {
        view.layoutIfNeeded()
    }
    
    func scrollViewDidEndZooming(_ scrollView: UIScrollView, with view: UIView?, atScale scale: CGFloat) {
        print("scrollViewDidEndZooming at scale \(scale)")
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        print("scrollViewDidScroll at offset \(scrollView.contentOffset)")
    }
}
