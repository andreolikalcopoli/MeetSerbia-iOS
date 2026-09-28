//
//  LocalitiesMapController.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 11. 5. 2026..
//

import UIKit
import MapboxMaps
import CoreLocation
import MapboxCommon

final class LocalitiesMapController: UIViewController {

    var onSelectLocality: ((Locality) -> Void)?

    private var mapView: MapView!
    private var pointAnnotationManager: PointAnnotationManager?

    private var localities: [Locality] = []
    private var localitiesByID: [String: Locality] = [:]
    private var currentlyDisplayedAnnotationIDs: Set<String> = []

    private var isUpdatingAnnotations = false
    private var isAnnotationSelected = false
    private var didLoadMap = false
    private var didCenterOnSerbia = false

    override func viewDidLoad() {
        super.viewDidLoad()
        setupMap()
    }

    func updateLocalities(_ localities: [Locality]) {
        self.localities = localities
        self.localitiesByID = Dictionary(
            uniqueKeysWithValues: localities.map { ($0.id, $0) }
        )

        isAnnotationSelected = false

        guard didLoadMap else {
            print("⚠️ Map not loaded yet")
            return
        }

        pointAnnotationManager?.annotations.removeAll()
        currentlyDisplayedAnnotationIDs.removeAll()

        addFilteredAnnotations()

        pointAnnotationManager?.delegate = self
    }

    private func setupMap() {
        let uri = StyleURI(
            rawValue: "mapbox://styles/meetserbia/clx2zlxb3005m01qqdv5j57zo/draft"
        )

        let mapInitOptions = MapInitOptions(styleURI: uri)

        mapView = MapView(frame: .zero, mapInitOptions: mapInitOptions)
        mapView.translatesAutoresizingMaskIntoConstraints = false
        mapView.isUserInteractionEnabled = true
        mapView.setupUserLocationPuck()
        mapView.gestures.delegate = self

        view.addSubview(mapView)

        NSLayoutConstraint.activate([
            mapView.topAnchor.constraint(equalTo: view.topAnchor),
            mapView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            mapView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            mapView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        pointAnnotationManager = mapView.annotations.makePointAnnotationManager()
        pointAnnotationManager?.delegate = self

        mapView.mapboxMap.onNext(event: .mapLoaded) { [weak self] _ in
            guard let self else { return }

            self.didLoadMap = true
            self.localise()
            self.addFilteredAnnotations()
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        // Deferred until the map has a real size — `camera(for:)` derives zoom
        // from the view's bounds, which are still zero during setupMap().
        guard !didCenterOnSerbia,
              mapView != nil,
              mapView.bounds.width > 0,
              mapView.bounds.height > 0 else { return }

        didCenterOnSerbia = true
        centerOnSerbia()
    }

    /// Points the camera at Serbia on first load without constraining it.
    ///
    /// This used to call `setCameraBounds`, which hard-locked panning and zoom to
    /// Serbia + 15%. Setting only the initial camera keeps the same default view
    /// while leaving the user free to pan and zoom out.
    private func centerOnSerbia() {
        let southWest = Constants.serbiaSouthWest
        let northEast = Constants.serbiaNorthEast

        let fitted = try? mapView.mapboxMap.camera(
            for: [southWest, northEast],
            camera: CameraOptions(),
            coordinatesPadding: UIEdgeInsets(top: 24, left: 24, bottom: 24, right: 24),
            maxZoom: nil,
            offset: nil
        )

        let camera = fitted ?? CameraOptions(
            center: CLLocationCoordinate2D(
                latitude: (southWest.latitude + northEast.latitude) / 2,
                longitude: (southWest.longitude + northEast.longitude) / 2
            ),
            zoom: 5.7
        )

        mapView.mapboxMap.setCamera(to: camera)
    }

    private func localise() {
        var settingServices: SettingsService {
            SettingsServiceFactory.getInstance(storageType: .persistent)
        }

        settingServices.set(
            key: MapboxCommonSettings.language,
            value: Constants().getMapLanguage()
        )
    }

    private func addFilteredAnnotations() {
        guard !isUpdatingAnnotations else { return }
        guard let pointAnnotationManager else { return }
        guard mapView != nil else { return }

        isUpdatingAnnotations = true
        defer { isUpdatingAnnotations = false }

        let visibleRegion = mapView.mapboxMap.coordinateBounds(for: mapView.bounds)
        let zoomLevel = mapView.mapboxMap.cameraState.zoom
        let maxAnnotations = maxAnnotationCount(for: zoomLevel)

        var visibleLocalities = localities.filter { locality in
            let coordinate = CLLocationCoordinate2D(
                latitude: locality.lat,
                longitude: locality.lon
            )

            return visibleRegion.contains(coordinate)
        }

        visibleLocalities.sort {
            if $0.priority == $1.priority {
                return $0.id < $1.id
            }

            return $0.priority > $1.priority
        }

        if visibleLocalities.count > maxAnnotations {
            visibleLocalities = Array(visibleLocalities.prefix(maxAnnotations))
        }

        let newIDs = Set(visibleLocalities.map { $0.id })

        let idsToRemove = currentlyDisplayedAnnotationIDs.subtracting(newIDs)
        let idsToAdd = newIDs.subtracting(currentlyDisplayedAnnotationIDs)

        for id in idsToRemove {
            if let index = pointAnnotationManager.annotations.firstIndex(where: {
                $0.userInfo?["id"] as? String == id
            }) {
                pointAnnotationManager.annotations.remove(at: index)
            }
        }

        let localitiesToAdd = visibleLocalities.filter {
            idsToAdd.contains($0.id)
        }

        let annotationsToAdd = localitiesToAdd.map { locality in
            makePointAnnotation(from: locality)
        }

        if !annotationsToAdd.isEmpty {
            pointAnnotationManager.annotations.append(contentsOf: annotationsToAdd)
        }

        currentlyDisplayedAnnotationIDs = newIDs
        
        pointAnnotationManager.delegate = self
    }

    private func makePointAnnotation(from locality: Locality) -> PointAnnotation {
        let coordinate = CLLocationCoordinate2D(
            latitude: locality.lat,
            longitude: locality.lon
        )

        var pointAnnotation = PointAnnotation(coordinate: coordinate)

        pointAnnotation.userInfo = ["id": locality.id]
        pointAnnotation.image = locality.resolveMapPin()
        pointAnnotation.iconAnchor = .bottom
        pointAnnotation.iconSize = .maximum(0.45, 0.45)

        return pointAnnotation
    }

    private func maxAnnotationCount(for zoomLevel: CGFloat) -> Int {
        switch zoomLevel {
        case ..<7:
            return 30
        case 7..<9:
            return 60
        case 9..<11:
            return 100
        case 11..<13:
            return 150
        default:
            return 250
        }
    }
}

extension LocalitiesMapController: AnnotationInteractionDelegate {

    func annotationManager(
        _ manager: AnnotationManager,
        didDetectTappedAnnotations annotations: [Annotation]
    ) {
        guard annotations.count == 1 else { return }
        guard let annotation = annotations.first as? PointAnnotation else {
            print("❌ Tapped annotation is not PointAnnotation")
            return
        }

        guard !isAnnotationSelected else { return }
        isAnnotationSelected = true

        let idFromUserInfo = annotation.userInfo?["id"] as? String
        let idFromImage = annotation.image?.name

        if let id = idFromUserInfo, let locality = localitiesByID[id] {
            onSelectLocality?(locality)
            return
        }

        if let imageID = idFromImage, let locality = localitiesByID[imageID] {
            onSelectLocality?(locality)
            return
        }

        isAnnotationSelected = false
    }
}

extension LocalitiesMapController: GestureManagerDelegate {

    func gestureManager(
        _ gestureManager: GestureManager,
        didBegin gestureType: GestureType
    ) {
        // NO-OP
    }

    func gestureManager(
        _ gestureManager: GestureManager,
        didEnd gestureType: GestureType,
        willAnimate: Bool
    ) {
        if !willAnimate {
            addFilteredAnnotations()
        }
    }

    func gestureManager(
        _ gestureManager: GestureManager,
        didEndAnimatingFor gestureType: GestureType
    ) {
        addFilteredAnnotations()
    }
}
