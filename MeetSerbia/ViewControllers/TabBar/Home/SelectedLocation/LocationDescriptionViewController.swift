//
//  LocationViewController.swift
//  MeetSerbia
//
//  Created by Nemanja Ducic on 9.3.23..
//

import Foundation
import UIKit
import Firebase
import AVFoundation
import AVKit
import iProgressHUD
import SwiftSoup
import Kingfisher
import CoreLocation
import MapboxDirections
import MapboxNavigationCore
import MapboxMaps
import MobileVLCKit

class LocationDescriptionViewController:UIViewController,UICollectionViewDelegate,UICollectionViewDataSource, UITextViewDelegate, CLLocationManagerDelegate{
    
    let imageDownloader = ImageDownloader()

    @IBOutlet weak var showButton: UIButton!
    @IBOutlet weak var startNavButton: UIButton!
    @IBOutlet weak var buttonLike: UIButton!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var sampleTextHolder: UITextView!
    @IBOutlet weak var imagesCollectionView: UICollectionView!
    private var swipeGestureRecognizer = UISwipeGestureRecognizer()
    private var swipeGestureRecognizerRight = UISwipeGestureRecognizer()
    private var locationHasVideo = false
    private var attributedDescription: NSAttributedString = NSAttributedString()
    private var videoURL: URL?
    var strings = [URL]()
    var locationManager = CLLocationManager()
    var videoStringPath = ""
    var id = ""
    var long = 0.0
    var lat = 0.0
    private var currentLocationDisplayed:  Locality?
    let label = UILabel()
    var locationImages = [UIImage]()
    private var navigationFinised = false
    private let networking  = NetworkService.shared
    
    private let customBackButton = UIButton(type: .system)
        
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.navigationController?.interactivePopGestureRecognizer?.isEnabled = false
        self.navigationController?.hidesBarsOnSwipe = false
        self.navigationController?.navigationBar.prefersLargeTitles = false
        self.extendedLayoutIncludesOpaqueBars = false
        self.automaticallyAdjustsScrollViewInsets = false
        
        initSetup()
    }
    
    func attributedString(from html: String) -> NSAttributedString? {
        guard let data = html.data(using: .utf8) else {
            return nil
        }
        
        do {
            let attributedString = try NSAttributedString(data: data, options: [.documentType: NSAttributedString.DocumentType.html], documentAttributes: nil)
            return attributedString
        } catch {
            print("Error creating attributed string from HTML: \(error)")
            return nil
        }
    }
    
    func fetchLocality() async {
        do {
            let model = try await networking.getLocality(id: id)
            
            self.videoStringPath = model.video
            
            self.currentLocationDisplayed = model
            switch UserDefaultsManager.language {
            case "en":
                self.nameLabel.text = model.nameEng
                self.sampleTextHolder.attributedText = model.descriptionEng.htmlToAttributedStringWithIncreasedFontSize
                if (model.descriptionEng == "<p><br></p>" || model.descriptionEng == nil || model.descriptionEng == "" || model.descriptionEng.count ?? 0 < 15){
                    if let image = UIImage(named: "notext") {
                        // Create a container view to hold both the background image and label
                        let backgroundContainer = UIView(frame: self.sampleTextHolder.bounds)
                        backgroundContainer.translatesAutoresizingMaskIntoConstraints = false
                        
                        // Set up the background image view
                        let backgroundImageView = UIImageView(image: image)
                        backgroundImageView.contentMode = .scaleAspectFill
                        backgroundImageView.frame = backgroundContainer.bounds
                        backgroundImageView.clipsToBounds = true
                        
                        // Add the background image view to the container
                        backgroundContainer.addSubview(backgroundImageView)
                        
                        // Create and configure the label
                        let bottomLabel = UILabel()
                        bottomLabel.text = LocalizationManager.shared.localizeString(localizableString: "preparation_desc")
                        bottomLabel.textColor = .blue
                        bottomLabel.font = UIFont.boldSystemFont(ofSize: 17)
                        
                        //                        bottomLabel.translatesAutoresizingMaskIntoConstraints = false
                        
                        backgroundContainer.addSubview(bottomLabel)
                        
                        self.sampleTextHolder.insertSubview(backgroundContainer, at: 0)
                        
                        NSLayoutConstraint.activate([
                            backgroundContainer.leadingAnchor.constraint(equalTo: self.sampleTextHolder.leadingAnchor),
                            backgroundContainer.trailingAnchor.constraint(equalTo: self.sampleTextHolder.trailingAnchor),
                            backgroundContainer.topAnchor.constraint(equalTo: self.sampleTextHolder.topAnchor),
                            backgroundContainer.bottomAnchor.constraint(equalTo: self.sampleTextHolder.bottomAnchor),
                            
                            bottomLabel.centerXAnchor.constraint(equalTo: backgroundImageView.centerXAnchor),
                            bottomLabel.bottomAnchor.constraint(equalTo: backgroundImageView.bottomAnchor, constant: -20)
                        ])
                        
                        self.sampleTextHolder.layoutIfNeeded()
                    }
                    
                }
            case "sr-Latn":
                self.nameLabel.text = model.nameLat ?? ""
                self.sampleTextHolder.attributedText = model.descriptionLat.htmlToAttributedStringWithIncreasedFontSize
                if (model.descriptionLat == "<p><br></p>" || model.descriptionLat == nil || model.descriptionLat == "" || model.descriptionLat.count ?? 0 < 15){
                    if let image = UIImage(named: "notext") {
                        // Create a container view to hold both the background image and label
                        let backgroundContainer = UIView(frame: self.sampleTextHolder.bounds)
                        backgroundContainer.translatesAutoresizingMaskIntoConstraints = false
                        
                        // Set up the background image view
                        let backgroundImageView = UIImageView(image: image)
                        backgroundImageView.contentMode = .scaleAspectFill
                        backgroundImageView.frame = backgroundContainer.bounds
                        backgroundImageView.clipsToBounds = true
                        
                        // Add the background image view to the container
                        backgroundContainer.addSubview(backgroundImageView)
                        
                        // Create and configure the label
                        let bottomLabel = UILabel()
                        bottomLabel.text = LocalizationManager.shared.localizeString(localizableString: "preparation_desc")
                        bottomLabel.textColor = .blue
                        bottomLabel.font = UIFont.boldSystemFont(ofSize: 17)
                        
                        bottomLabel.translatesAutoresizingMaskIntoConstraints = false
                        
                        backgroundContainer.addSubview(bottomLabel)
                        
                        self.sampleTextHolder.insertSubview(backgroundContainer, at: 0)
                        
                        NSLayoutConstraint.activate([
                            backgroundContainer.leadingAnchor.constraint(equalTo: self.sampleTextHolder.leadingAnchor),
                            backgroundContainer.trailingAnchor.constraint(equalTo: self.sampleTextHolder.trailingAnchor),
                            backgroundContainer.topAnchor.constraint(equalTo: self.sampleTextHolder.topAnchor),
                            backgroundContainer.bottomAnchor.constraint(equalTo: self.sampleTextHolder.bottomAnchor),
                            
                            bottomLabel.centerXAnchor.constraint(equalTo: backgroundImageView.centerXAnchor),
                            bottomLabel.bottomAnchor.constraint(equalTo: backgroundImageView.bottomAnchor, constant: -10)
                        ])
                        
                        self.sampleTextHolder.layoutIfNeeded()
                    }
                    
                }
            default:
                self.nameLabel.text = model.nameCir
                self.sampleTextHolder.attributedText = model.descriptionCir.htmlToAttributedStringWithIncreasedFontSize
                if (model.descriptionCir == "<p><br></p>" ||  model.descriptionCir == "" || model.descriptionCir.count < 15){
                    if let image = UIImage(named: "notext") {
                        // Create a container view to hold both the background image and label
                        let backgroundContainer = UIView(frame: self.sampleTextHolder.bounds)
                        backgroundContainer.translatesAutoresizingMaskIntoConstraints = false
                        
                        // Set up the background image view
                        let backgroundImageView = UIImageView(image: image)
                        backgroundImageView.contentMode = .scaleAspectFill
                        backgroundImageView.frame = backgroundContainer.bounds
                        backgroundImageView.clipsToBounds = true
                        
                        // Add the background image view to the container
                        backgroundContainer.addSubview(backgroundImageView)
                        
                        // Create and configure the label
                        let bottomLabel = UILabel()
                        bottomLabel.text = LocalizationManager.shared.localizeString(localizableString: "preparation_desc")
                        bottomLabel.textColor = .blue
                        bottomLabel.font = UIFont.boldSystemFont(ofSize: 17)
                        
                        bottomLabel.translatesAutoresizingMaskIntoConstraints = false
                        
                        backgroundContainer.addSubview(bottomLabel)
                        
                        self.sampleTextHolder.insertSubview(backgroundContainer, at: 0)
                        
                        NSLayoutConstraint.activate([
                            backgroundContainer.leadingAnchor.constraint(equalTo: self.sampleTextHolder.leadingAnchor),
                            backgroundContainer.trailingAnchor.constraint(equalTo: self.sampleTextHolder.trailingAnchor),
                            backgroundContainer.topAnchor.constraint(equalTo: self.sampleTextHolder.topAnchor),
                            backgroundContainer.bottomAnchor.constraint(equalTo: self.sampleTextHolder.bottomAnchor),
                            
                            bottomLabel.centerXAnchor.constraint(equalTo: backgroundImageView.centerXAnchor),
                            bottomLabel.bottomAnchor.constraint(equalTo: backgroundImageView.bottomAnchor, constant: -10)
                        ])
                        
                        self.sampleTextHolder.layoutIfNeeded()
                    }
                    
                }
            }
            if (model.images.count == 0 || model.images.isEmpty || model.images.first == "") {
                let bottomLabel = UILabel()
                let labelText = LocalizationManager.shared.localizeString(localizableString: "preparation")
                bottomLabel.text = labelText
                print("Label text: \(labelText)") // Check if text is set correctly
                bottomLabel.textColor = .blue
                bottomLabel.font = UIFont.boldSystemFont(ofSize: 17)
                
                bottomLabel.translatesAutoresizingMaskIntoConstraints = false
                
                self.imagesCollectionView.addSubview(bottomLabel)
                self.imagesCollectionView.bringSubviewToFront(bottomLabel)
                
                // Set up constraints for the label
                NSLayoutConstraint.activate([
                    bottomLabel.centerXAnchor.constraint(equalTo: self.imagesCollectionView.centerXAnchor),
                    bottomLabel.bottomAnchor.constraint(equalTo: self.imagesCollectionView.bottomAnchor, constant: 225), // 10 points from the bottom
                    bottomLabel.leadingAnchor.constraint(greaterThanOrEqualTo: self.imagesCollectionView.leadingAnchor, constant: 10), // Optional: Padding from the left
                    bottomLabel.trailingAnchor.constraint(lessThanOrEqualTo: self.imagesCollectionView.trailingAnchor, constant: -10) // Optional: Padding from the right
                ])
                // Force layout update if necessary
                self.imagesCollectionView.layoutIfNeeded()
            }
            
            if Constants().userDefLoginKey == true{
                if UserDefaultsManager.getArray().contains(self.id){
                    self.buttonLike.setImage(UIImage(systemName: "heart.fill"), for: .normal)
                    
                } else {
                    self.buttonLike.setImage(UIImage(systemName: "heart"), for: .normal)
                    
                }
                
            } else {
                self.buttonLike.isHidden = true
            }
            
            if model.video != "novideo" {
                self.locationHasVideo = true
                playVLCVideo(in: imagesCollectionView)
            }
                
            self.networking.downloadImages(from: model.images) { images, error in
                defer {
                    self.view.dismissProgress()
                }
                
                if let error = error {
                    print("Error downloading images: \(error.localizedDescription)")
                } else {
                    self.locationImages = images ?? [UIImage(named: "noimg")!]
                    self.imagesCollectionView.reloadData()
                }
            }
        } catch {
            DispatchQueue.main.async {
                self.view.dismissProgress()
                self.showToast(message: "Error loading locality")
            }
            print("Failed to fetch locality: \(error)")
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        Task {
            await fetchLocality()
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        if let layout = imagesCollectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.itemSize = imagesCollectionView.bounds.size
            //layout.invalidateLayout()
        }
    }
    
    private func initSetup() {
        let nib = UINib(nibName: "ImagesCollectionViewCell", bundle: nil)
        iProgressHUD.sharedInstance().attachProgress(toView: self.view)
        imagesCollectionView.register(nib, forCellWithReuseIdentifier: "imagesCell")
        imagesCollectionView.dataSource = self
        imagesCollectionView.delegate = self
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = imagesCollectionView.frame.size
        layout.minimumLineSpacing = 0
        layout.sectionInset = .zero
        layout.minimumInteritemSpacing = 0
        imagesCollectionView.collectionViewLayout = layout
        sampleTextHolder.delegate = self
        locationManager.delegate = self
        view.showProgress()
        view.updateCaption(text: LocalizationManager.shared.localizeString(localizableString:"loadingText"))
        startNavButton.setCustomFont(title: LocalizationManager.shared.localizeString(localizableString:"drawMyRoute").uppercased(), for: .normal)
        showButton.setCustomFont(title: LocalizationManager.shared.localizeString(localizableString:"show").uppercased(), for: .normal)
        locationManager.requestWhenInUseAuthorization()
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.startUpdatingLocation()
        
        swipeGestureRecognizer = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipeLeft(_:)))
        swipeGestureRecognizer.direction = .left
        swipeGestureRecognizerRight.direction = .left
        swipeGestureRecognizerRight = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipe(_:)))
        sampleTextHolder.isSelectable = true
        sampleTextHolder.dataDetectorTypes = .link
        sampleTextHolder.isScrollEnabled = true
        sampleTextHolder.isUserInteractionEnabled = true
        sampleTextHolder.isEditable = false
        var config = UIButton.Configuration.filled()
        config.imagePadding = 30
        config.baseBackgroundColor = .white
        config.baseForegroundColor = . red
        buttonLike.configuration = config
        
        setupBackButton()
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
            customBackButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            customBackButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            customBackButton.widthAnchor.constraint(equalToConstant: 44),
            customBackButton.heightAnchor.constraint(equalToConstant: 44)
        ])

        view.bringSubviewToFront(customBackButton)
    }
    
    @objc private func backButtonTapped() {
        if let navigationController = navigationController,
           navigationController.viewControllers.count > 1 {
            navigationController.popViewController(animated: true)
        } else if presentingViewController != nil {
            dismiss(animated: true)
        } else {
            navigationController?.popViewController(animated: true)
        }
    }
    
    @IBOutlet weak var heightImageCollection: NSLayoutConstraint!
    @IBOutlet weak var mtsSponsorImage: UIImageView!
    
    @IBOutlet weak var textButtonsSpacing: NSLayoutConstraint!
    @IBOutlet weak var textMtsSpacing: NSLayoutConstraint!
    
    @IBOutlet weak var nameBottomConstraint: NSLayoutConstraint!
    @IBOutlet weak var nameTopConstraint: NSLayoutConstraint!
    
    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        
        coordinator.animate(alongsideTransition: { _ in
            let isLandscape = size.width > size.height
                        
            self.textButtonsSpacing.constant = isLandscape ? 0 : 45
            self.textMtsSpacing.constant = isLandscape ? 0 : 8
            self.nameTopConstraint.constant = isLandscape ? 10 : 20
            self.nameBottomConstraint.constant = isLandscape ? 10 : 20
            
            self.startNavButton.alpha = isLandscape ? 0 : 1
            self.startNavButton.isEnabled = !isLandscape
            
            self.showButton.alpha = isLandscape ? 0 : 1
            self.showButton.isEnabled = !isLandscape
            
            self.heightImageCollection.constant = isLandscape ? 300 : 250
            self.view.layoutIfNeeded()
            
            if let layout = self.imagesCollectionView.collectionViewLayout as? UICollectionViewFlowLayout {
                layout.itemSize = CGSize(width: size.width, height: self.heightImageCollection.constant)
                layout.invalidateLayout()
            }
        }, completion: nil)
    }
    
    @objc func handleSwipe(_ gestureRecognizer: UISwipeGestureRecognizer){
        playVLCVideo(in: imagesCollectionView)
    }
           
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        locationImages.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = imagesCollectionView.dequeueReusableCell(withReuseIdentifier: "imagesCell", for: indexPath) as! ImagesCollectionViewCell
            cell.locationImage.image = locationImages[indexPath.row]
    
             return cell
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if imagesCollectionView.isScrollEnabled {
            performSegue(withIdentifier: "newident", sender: nil)
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let contentOffset = scrollView.contentOffset
        
        if contentOffset.x < 0 && locationHasVideo {
            playVLCVideo(in: imagesCollectionView)
        }
    }
    
    private var mediaPlayer: VLCMediaPlayer?
    
    private func playVLCVideo(in containerView: UIView) {
        guard let encodedPath = videoStringPath.codeImagePath() else {
            print("❌ Failed to encode path.")
            //e.sharedInstance().dismiss()
            return
        }

        
        let urlString = Constants.BASE_URL + "/files/" + encodedPath
        
        guard let videoURL = URL(string: urlString) else {
            print("❌ Invalid video URL.")
            //iProgressHUD.sharedInstance().dismiss()
            return
        }
        
        // Create video view container
        containerView.backgroundColor = .white
        view.addSubview(containerView)
        
        mediaPlayer = VLCMediaPlayer()
        mediaPlayer?.drawable = containerView
        mediaPlayer?.media = VLCMedia(url: videoURL)
        
        // ✅ Add this to log errors and state
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(logPlayerState),
            name: .VLCMediaPlayerStateChanged,
            object: mediaPlayer
        )
        
        // Start playback
        mediaPlayer?.play()
    }
    
    @objc func logPlayerState() {
        guard let state = mediaPlayer?.state else { return }
        
        switch state {
        case .playing:
            print("✅ VLC: Playing")
        case .buffering:
            print("⏳ VLC: Buffering")
        case .ended:
            DispatchQueue.main.async {
                self.stopVideoAndShowImages()
            }
            print("🏁 VLC: Playback ended")
        case .error:
            DispatchQueue.main.async {
                self.stopVideoAndShowImages()
            }
            print("❌ VLC: Playback error occurred")
        case .stopped:
            print("⏹ VLC: Stopped")
        default:
            print("ℹ️ VLC: State changed: \(state.rawValue)")
        }
    }
    
    private func stopVideoAndShowImages() {
        if !locationImages.isEmpty {
            mediaPlayer?.stop()
            mediaPlayer = nil
            
            imagesCollectionView.backgroundColor = .clear
            imagesCollectionView.reloadData()
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            if self.locationImages.count > 0 {
                self.imagesCollectionView.scrollToItem(at: IndexPath(item: 0, section: 0), at: .centeredHorizontally, animated: false)
            }
        }
    }
    
    @objc func handleSwipeLeft(_ gestureRecognizer: UISwipeGestureRecognizer) {
        if gestureRecognizer.state == .ended {
            mediaPlayer?.stop()
            mediaPlayer = nil
            
            self.imagesCollectionView.isScrollEnabled = true
            imagesCollectionView.removeGestureRecognizer(swipeGestureRecognizer)
            imagesCollectionView.reloadData()
            if locationImages.count == 1 {
                imagesCollectionView.addGestureRecognizer(swipeGestureRecognizerRight)
                imagesCollectionView.isScrollEnabled = false
            }
        }
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "newident" {
            if let viewController = segue.destination as? PreviewImageViewController {
                if let selectedIndexPath = imagesCollectionView.indexPathsForSelectedItems?.first {
                    let cell = imagesCollectionView.cellForItem(at: selectedIndexPath) as? ImagesCollectionViewCell
                    if let image = cell?.locationImage.image {
                        viewController.setImage = image
                        viewController.num = selectedIndexPath.row
                        viewController.araayOfImages = locationImages
                    }
                    
                }
            }
        } else if segue.identifier == "toLocationNavigation" {
            if let viewController = segue.destination as? TravelViewController {
                viewController.directNavigation = true
            }
        }
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        
        mediaPlayer?.stop()
        mediaPlayer = nil
        
        AppUtility.lockOrientation([.portrait,.landscapeRight,.landscapeLeft])
        view.dismissProgress()
    }
    
    @IBAction func startNavButtonClick(_ sender: Any) {
        view.showProgress()
        
        if let currentLocation = locationManager.location {
            CLGeocoder().reverseGeocodeLocation(currentLocation) { placemarks, error in
                if let error = error {
                    print("Error getting location: \(error.localizedDescription)")
                } else if (placemarks?.first) != nil {
                    let origin = CLLocationCoordinate2D(latitude: currentLocation.coordinate.latitude, longitude: currentLocation.coordinate.longitude)
                    
                    let viewController =  UIStoryboard.init(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "TravelVC") as? TravelViewController
                    viewController?.directNavigation = true
                    viewController?.selectedLocationEnd =  self.currentLocationDisplayed
                    viewController?.currentLatitude = origin.latitude
                    viewController?.currentLongitude = origin.longitude
                    viewController?.localityImageEnd =  (self.currentLocationDisplayed?.images.count ?? 0) > 0 ? self.currentLocationDisplayed?.images[0] : Constants.DEFAULT_IMAGE
                    if let navigationController = self.navigationController {
                        navigationController.pushViewController(viewController!, animated: true)
                    } else {
                        viewController?.modalPresentationStyle = .fullScreen
                        self.present(viewController!, animated: true)
                    }
                }}}
    }
    
    @IBAction func buttonLikeClick(_ sender: Any) {
        if buttonLike.currentImage == UIImage(systemName: "heart.fill") {
            buttonLike.setImage(UIImage(systemName: "heart"), for: .normal)
            Task{
                do {
                    try await networking.removeFavouriteLocation(locationId: currentLocationDisplayed?.id ?? "")
                    UserDefaultsManager.removeElement(currentLocationDisplayed?.id ?? "")
                    
                    NotificationCenter.default.post(
                        name: .favouriteLocationsChanged,
                        object: currentLocationDisplayed?.id
                    )
                } catch {
                    showToast(message: "loading_error")
                }
            }
        } else {
            buttonLike.setImage(UIImage(systemName: "heart.fill"), for: .normal)
            Task{
                do {
                    try await networking.saveFavouriteLocation(locationId: currentLocationDisplayed?.id ?? "")
                    UserDefaultsManager.addElement(currentLocationDisplayed?.id ?? "")
                    
                    NotificationCenter.default.post(
                        name: .favouriteLocationsChanged,
                        object: currentLocationDisplayed?.id
                    )
                } catch {
                    showToast(message: "loading_error")
                }
            }
        }
    }
    
    @IBAction func showButtonClick(_ sender: Any) {
        let viewController =  UIStoryboard.init(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "FavouriteMapVC") as? FavouriteMapViewController
        viewController!.reciverdLocations.append(currentLocationDisplayed!)
        if let navigationController = self.navigationController {
            navigationController.pushViewController(viewController!, animated: true)
        } else {
            viewController?.modalPresentationStyle = .fullScreen
            self.present(viewController!, animated: true)
        }
    }
    
}

extension Notification.Name {
    static let VLCMediaPlayerStateChanged = Notification.Name("VLCMediaPlayerStateChanged")
    static let favouriteLocationsChanged = Notification.Name("favouriteLocationsChanged")
}
