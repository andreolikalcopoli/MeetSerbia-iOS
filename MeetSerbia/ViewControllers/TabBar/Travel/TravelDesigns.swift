//
//  TravelDesigns.swift
//  mts Meet Serbia
//
//  Created by Nemanja Ducic on 26.11.24..
//

import Foundation
import UIKit
import MapboxMaps
class TravelDesigns {
    func setupButtons(drawRouteButton:UIButton,saveRoutesButton:UIButton,startNavButton:UIButton,waypointButton:UIButton,showLocalitiesButton:UIButton,counterLabel:UILabel) {
        let largeImageDrawRoute = UIImage(named: "draw_route")
        let largeImageSaveRoute = UIImage(named: "save_route")
        let largeImageWaypoints = UIImage(named: "waypoints")
        let largeImageNavigate = UIImage(named: "navigate")
        let largeImageShowLocalities = UIImage(named: "show_loc")
        
        let scaledImageDrawRoute = AppUtility().resizeImage(image: largeImageDrawRoute!, targetSize: CGSize(width: 40, height: 40))
        let scaledImageSaveRoute = AppUtility().resizeImage(image: largeImageSaveRoute!, targetSize: CGSize(width: 25, height: 25))
        let scaledImageWaypoints = AppUtility().resizeImage(image: largeImageWaypoints!, targetSize: CGSize(width: 25, height: 25))
        let scaledImageNavigate = AppUtility().resizeImage(image: largeImageNavigate!, targetSize: CGSize(width: 25, height: 25))
        let scaledImageShowLocalities = AppUtility().resizeImage(image: largeImageShowLocalities!, targetSize: CGSize(width: 30, height: 30))
        drawRouteButton.setImage(scaledImageDrawRoute, for: .normal)
        drawRouteButton.setTitleColor(.white, for: .normal)
        if let attrFont = UIFont(name: "Helvetica", size: 10 ) {
            let attrParagraphStyle = NSMutableParagraphStyle()
            let fontDescriptor = attrFont.fontDescriptor.withSymbolicTraits(.traitBold) ?? attrFont.fontDescriptor
            
            let boldFont = UIFont(descriptor: fontDescriptor, size: 10)
            attrParagraphStyle.lineBreakMode = .byWordWrapping
            
            attrParagraphStyle.alignment = .center
            
            let attributes: [NSAttributedString.Key: Any] = [
                .font: boldFont,
                .paragraphStyle: attrParagraphStyle
            ]
            
            let attrTitledraw = NSAttributedString(string: LocalizationManager.shared.localizeString(localizableString:"drawMyRoute"), attributes: attributes)
            let attrTitlesave = NSAttributedString(string: LocalizationManager.shared.localizeString(localizableString:"getSaveRoute"), attributes: attributes)
            let attrTitlenav = NSAttributedString(string: LocalizationManager.shared.localizeString(localizableString:"getMyPath"), attributes: attributes)
            let attrTitleway = NSAttributedString(string: LocalizationManager.shared.localizeString(localizableString:"waypoints"), attributes: attributes)
            let attrTitleshow = NSAttributedString(string: LocalizationManager.shared.localizeString(localizableString:"getShowLocalities"), attributes: attributes)
            
            drawRouteButton.setAttributedTitle(attrTitledraw, for: .normal)
            saveRoutesButton.setAttributedTitle(attrTitlesave, for: .normal)
            startNavButton.setAttributedTitle(attrTitlenav, for: .normal)
            waypointButton.setAttributedTitle(attrTitleway, for: .normal)
            showLocalitiesButton.setAttributedTitle(attrTitleshow, for: .normal)
            
            drawRouteButton.titleLabel?.numberOfLines = 2
            drawRouteButton.titleLabel?.lineBreakMode = .byWordWrapping
            
            saveRoutesButton.titleLabel?.numberOfLines = 2
            saveRoutesButton.titleLabel?.lineBreakMode = .byWordWrapping
            
            
            startNavButton.titleLabel?.lineBreakMode = .byWordWrapping
            
            waypointButton.titleLabel?.numberOfLines = 2
            waypointButton.titleLabel?.lineBreakMode = .byWordWrapping
            
            
            showLocalitiesButton.titleLabel?.lineBreakMode = .byWordWrapping
        }
        startNavButton.setImage(scaledImageNavigate, for: .normal)
        startNavButton.setTitleColor(.white, for: .normal)
        var configurationFilled = UIButton.Configuration.filled()
        configurationFilled.imagePlacement = .top
        configurationFilled.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)
        configurationFilled.baseBackgroundColor  = Constants.brandBlue

        // These two carry their configuration from the storyboard, so only the
        // background colour is overridden rather than the whole configuration.
        drawRouteButton.configuration?.baseBackgroundColor = Constants.brandBlue
        saveRoutesButton.configuration?.baseBackgroundColor = Constants.brandBlue

        startNavButton.configuration = configurationFilled

        
        saveRoutesButton.setImage(scaledImageSaveRoute, for: .normal)
        saveRoutesButton.setTitleColor(.white, for: .normal)
        
        
        showLocalitiesButton.setImage(scaledImageShowLocalities, for: .normal)
        showLocalitiesButton.setTitleColor(.white, for: .normal)
        showLocalitiesButton.configuration = configurationFilled
        
        waypointButton.setImage(scaledImageWaypoints, for: .normal)
        waypointButton.setTitleColor(.white, for: .normal)
        waypointButton.configuration = configurationFilled
        
        counterLabel.translatesAutoresizingMaskIntoConstraints = false
        counterLabel.backgroundColor = UIColor.white
        counterLabel.textColor = UIColor.blue
        counterLabel.font = UIFont.systemFont(ofSize: 12, weight: .bold)
        counterLabel.textAlignment = .center
        counterLabel.text = "0"
        counterLabel.layer.cornerRadius = 5
        counterLabel.layer.masksToBounds = true
        
        waypointButton.addSubview(counterLabel)
        
        NSLayoutConstraint.activate([
            counterLabel.widthAnchor.constraint(equalToConstant: 20),
            counterLabel.heightAnchor.constraint(equalToConstant: 20),
            counterLabel.topAnchor.constraint(equalTo: waypointButton.topAnchor, constant: 0),
            counterLabel.trailingAnchor.constraint(equalTo: waypointButton.trailingAnchor, constant: 0)
        ])
        
    }

}

class AnnotationPopupView: UIView {

    let imageView: UIImageView = {
        let imgView = UIImageView()
        imgView.contentMode = .scaleAspectFill
        imgView.clipsToBounds = true
        imgView.layer.cornerRadius = 10
        imgView.translatesAutoresizingMaskIntoConstraints = false
        return imgView
    }()

    let label: UILabel = {
        let lbl = UILabel()
        lbl.textAlignment = .center
        lbl.font = UIFont.boldSystemFont(ofSize: 16)
        lbl.numberOfLines = 0
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    let closeButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("✖︎", for: .normal)
        btn.tintColor = .white
        btn.backgroundColor = .black
        btn.layer.cornerRadius = 15
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupView() {
        backgroundColor = UIColor.black.withAlphaComponent(0.8)
        layer.cornerRadius = 12
        translatesAutoresizingMaskIntoConstraints = false
        
        addSubview(imageView)
        addSubview(label)
        addSubview(closeButton)

        NSLayoutConstraint.activate([
            closeButton.topAnchor.constraint(equalTo: topAnchor, constant: 5),
            closeButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -5),
            closeButton.widthAnchor.constraint(equalToConstant: 30),
            closeButton.heightAnchor.constraint(equalToConstant: 30),

            imageView.topAnchor.constraint(equalTo: topAnchor, constant: 10),
            imageView.centerXAnchor.constraint(equalTo: centerXAnchor),
            imageView.widthAnchor.constraint(equalToConstant: 80),
            imageView.heightAnchor.constraint(equalToConstant: 80),

            label.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 8),
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 10),
            label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -10),
            label.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -10)
        ])

        closeButton.addTarget(self, action: #selector(dismissView), for: .touchUpInside)
    }

    @objc private func dismissView() {
        self.removeFromSuperview()
    }

    func configure(with annotation: PointAnnotation) {
        label.text = annotation.userInfo?["name"] as? String ?? "Unknown"
        
        if let imageUrl = annotation.userInfo?["image"] as? String {
            NetworkService.shared.downloadImage(from: imageUrl) { image, error in
                DispatchQueue.main.async {
                    if let image = image {
                        self.imageView.image = image
                    } else {
                        self.imageView.image = UIImage(named: "noimg")
                    }
                }
            }
        }
    }
}
