//
//  FavouriteMapViewController.swift
//  MeetSerbia
//
//  Created by Nemanja Ducic on 22.3.24..
//

import UIKit
import MapboxCommon
import MapboxMaps
import MapboxCoreMaps

// MARK: - FavouriteMapViewController

class FavouriteMapViewController: UIViewController {
    
    // MARK: - Outlets
    
    @IBOutlet weak var mapholderView: UIView!
    
    // MARK: - Properties
    
    var reciverdLocations = [Locality]()
    var singleLocation = [Locality]()
    
    private var mapView: MapView!
    private var pointAnnotationManager: PointAnnotationManager?
    
    private var localitiesByID: [String: Locality] = [:]
    private var isAnnotationSelected = false
    
    private let customBackButton = UIButton(type: .system)
    
    private let serbiaSouthWest = CLLocationCoordinate2D(latitude: 42.245826, longitude: 18.829444)
    private let serbiaNorthEast = CLLocationCoordinate2D(latitude: 46.193056, longitude: 23.013334)
    private let serbiaCenter = CLLocationCoordinate2D(latitude: 44.801601, longitude: 20.465027)
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .black
        navigationController?.setNavigationBarHidden(true, animated: false)
        
        localitiesByID = Dictionary(
            uniqueKeysWithValues: reciverdLocations.map { ($0.id, $0) }
        )
        
        setupMapHolderFullscreen()
        setupMapView()
        setupAnnotationManager()
        setupCameraBounds()
        setupBackButton()
        addAnnotations(reciverdLocations)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        isAnnotationSelected = false
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        mapView?.frame = mapholderView.bounds
        view.bringSubviewToFront(customBackButton)
    }
    
    // MARK: - Setup
    
    private func setupMapHolderFullscreen() {
        mapholderView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            mapholderView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            mapholderView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            mapholderView.topAnchor.constraint(equalTo: view.topAnchor),
            mapholderView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func setupMapView() {
        let uri = StyleURI(
            rawValue: "mapbox://styles/meetserbia/clx2zlxb3005m01qqdv5j57zo/draft"
        )

        let options = MapInitOptions(
            cameraOptions: CameraOptions(center: serbiaCenter, zoom: 9.0),
            styleURI: uri
        )
        
        mapView = MapView(frame: mapholderView.bounds, mapInitOptions: options)
        mapView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        mapView.isUserInteractionEnabled = true
        mapView.setupUserLocationPuck()
        mapView.ornaments.options.scaleBar.visibility = .hidden
        
        mapholderView.addSubview(mapView)
    }
    
    private func setupAnnotationManager() {
        pointAnnotationManager = mapView.annotations.makePointAnnotationManager()
        pointAnnotationManager?.delegate = self
    }
    
    private func setupCameraBounds() {
        let bounds = CoordinateBounds(
            southwest: serbiaSouthWest,
            northeast: serbiaNorthEast
        )
        
        try? mapView.mapboxMap.setCameraBounds(
            with: CameraBoundsOptions(bounds: bounds)
        )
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
        if let navigationController = navigationController,
           navigationController.viewControllers.count > 1 {
            navigationController.popViewController(animated: true)
        } else {
            dismiss(animated: true)
        }
    }
    
    // MARK: - Annotations
    
    func addAnnotations(_ locations: [Locality]) {
        localitiesByID = Dictionary(
            uniqueKeysWithValues: locations.map { ($0.id, $0) }
        )
        
        let annotations = locations.map { makeAnnotation(for: $0) }
        
        pointAnnotationManager?.annotations.removeAll()
        pointAnnotationManager?.annotations.append(contentsOf: annotations)
        pointAnnotationManager?.delegate = self
        
        if let first = locations.first {
            let camera = CameraOptions(
                center: CLLocationCoordinate2D(latitude: first.lat, longitude: first.lon),
                zoom: 9.0
            )
            
            mapView.mapboxMap.setCamera(to: camera)
        }
        
        view.dismissProgress()
    }
    
    private func makeAnnotation(for location: Locality) -> PointAnnotation {
        let coordinate = CLLocationCoordinate2D(
            latitude: location.lat,
            longitude: location.lon
        )
        
        var annotation = PointAnnotation(coordinate: coordinate)
        
        annotation.userInfo = ["id": location.id]
        annotation.image = location.resolveMapPin()
        annotation.iconAnchor = .bottom
        annotation.iconSize = .maximum(0.45, 0.45)

        return annotation
    }
    
    private func openLocation(_ locality: Locality) {
        guard let vc = UIStoryboard(name: "Main", bundle: .main)
            .instantiateViewController(withIdentifier: "locationDescVC") as? LocationDescriptionViewController else {
            isAnnotationSelected = false
            return
        }
        
        vc.id = locality.id
        vc.long = locality.lon
        vc.lat = locality.lat
        
        if let navigationController = navigationController {
            navigationController.pushViewController(vc, animated: true)
        } else {
            vc.modalPresentationStyle = .fullScreen
            present(vc, animated: true)
        }
    }
    
    // MARK: - Orientation
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .allButUpsideDown
    }
}

// MARK: - AnnotationInteractionDelegate

extension FavouriteMapViewController: AnnotationInteractionDelegate {
    
    func annotationManager(
        _ manager: AnnotationManager,
        didDetectTappedAnnotations annotations: [Annotation]
    ) {
        guard annotations.count == 1 else { return }
        guard let annotation = annotations.first as? PointAnnotation else {
            isAnnotationSelected = false
            return
        }
        
        guard !isAnnotationSelected else { return }
        isAnnotationSelected = true
        
        let idFromUserInfo = annotation.userInfo?["id"] as? String
        let idFromImage = annotation.image?.name
        
        if let id = idFromUserInfo,
           let locality = localitiesByID[id] {
            openLocation(locality)
            return
        }
        
        if let imageID = idFromImage,
           let locality = localitiesByID[imageID] {
            openLocation(locality)
            return
        }
        
        isAnnotationSelected = false
    }
}
