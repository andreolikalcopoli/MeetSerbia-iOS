//
//  TravelViewController.swift
//  MeetSerbia
//
//  Created by Andrija Randjelovic on 9.3.23..
//

import UIKit
import MapboxMaps
import MapboxCoreMaps
import CoreLocation
import Firebase
import MapboxCommon
import MapboxNavigationCore
import MapboxNavigationUIKit
import MapboxDirections
import iProgressHUD
import FirebaseStorage
import SCLAlertView
import Foundation

class TravelViewController: UIViewController, UISearchBarDelegate, UITableViewDelegate, UITableViewDataSource, NavigationFilterTapped, GpsStatusListener, SelectedFiltersNavigationDelegate, AddPointAndReroute {

    func point(waypoint: WaypointWithName) {
        addWaypoint(
            newWaypoint: CLLocationCoordinate2D(
                latitude: waypoint.waypoint.lat,
                longitude: waypoint.waypoint.lon
            ),
            name: waypoint.name
        )
    }

    func didSelectFilters(_ filters: [String]) {
        getAnnotationsForNavigation(categories: filters) { [self] locations in
            addAnnotations(locations, tolls: [], to: navigationViewController?.navigationMapView?.mapView)
        }
    }

    func didSelectRow(index: Int) {
        showSubcategoriesIfNeeded(at: index)
    }

    func buttonTapped(in cell: CategoriesInNavigationTableViewCell) {
        guard let indexPath = filterViewTableView.indexPath(for: cell) else {
            return
        }
        filterSelected[indexPath.row].toggle()
        stringFilters.toggle(element: filterCellData[indexPath.row].categoryLat.lowercased())
        filterViewTableView.reloadData()
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .allButUpsideDown
    }

    var landscapeConstraints: [NSLayoutConstraint] = []
    private var isAnotationSelected = false

    // LOCAL HOLDERS
    private var coordinatesForPointsFromAdd = [WaypointWithName]()
    var waypointsArray: [Waypoint] = []
    var wayPointsAditionalyAded: [Waypoint] = []
    var pointAnnotationManager: PointAnnotationManager?
    var selectedAnnotation: PointAnnotation?
    private var selectedLocationStart: Locality?
    var selectedLocationEnd: Locality?
    var currentLatitude: CLLocationDegrees?
    var currentLongitude: CLLocationDegrees?
    private var filteredData = [String]()
    var didSelectSearchForStartingPoint = false
    private var isNavigationFinished = false
    private var stringFilters = [String]()
    var localityImageEnd: String?
    var zoomAnnotations = [PointAnnotation]()
    private var isNavStart: Bool?
    let designs = TravelDesigns()

    private var filterSelected = [false, false, false, false, false, false, false, false, false, false, false, false, false]
    private var filterCellData = CategoryData().items
    var isShowingSubcategories = false
    let counterLabel = UILabel()
    var savedRoute = CustomRoute()
    var routeFromDetails: MeetSerbiaRoute?
    private var registration = false
    private var didCenterOnAppear = false

    // OUTLETS
    @IBOutlet weak var tableViewTopConstraint: NSLayoutConstraint!
    @IBOutlet weak var mhHolderView: UIView!
    @IBOutlet weak var holderImage: UIImageView!
    @IBOutlet weak var addbtn: UIButton!
    @IBOutlet weak var holderLabel: UILabel!
    @IBOutlet weak var holderView: UIStackView!
    @IBOutlet weak var saveRoutesButton: UIButton!
    @IBOutlet weak var showLocalitiesButton: UIButton!
    @IBOutlet weak var startNavButton: UIButton!
    @IBOutlet weak var searchTableBiew: UITableView!
    @IBOutlet weak var searchEnd: UISearchBar!
    @IBOutlet weak var seachStart: UISearchBar!
    internal var mapView: MapView!
    @IBOutlet weak var stackView: UIStackView!
    @IBOutlet weak var searchTopConstraint: NSLayoutConstraint!
    @IBOutlet weak var stackViewBottomConstraint: NSLayoutConstraint!
    
    // FILTER VIEW
    @IBOutlet weak var filtersViewHolder: UIView!
    @IBOutlet weak var filterViewLabel: UILabel!
    @IBOutlet weak var filterViewButton: UIButton!
    @IBOutlet weak var filterViewBar: UISlider!
    @IBOutlet weak var filterViewTableView: UITableView!
    @IBOutlet weak var filterViewBottomLabel: UILabel!
    @IBOutlet weak var kmLabel: UILabel!
    @IBOutlet weak var buttonBack: UIButton!

    // ADDED WAYPOINTS VIEW
    @IBOutlet weak var addedWaypointsViewHolder: UIView!
    @IBOutlet weak var addedWaypoitstitleLabel: UILabel!
    @IBOutlet weak var addedWaypointsTableView: UITableView!

    var navigationViewController: NavigationViewController?

    var alertView: SCLAlertView!
    var overlayView: UIView!
    let label = UILabel()
    let imageView = UIImageView()
    var waypointsWithNames: [WaypointWithName] = []
    var waypointsWithNamesAdded: [WaypointWithName] = []
    var setHolder: [WaypointWithName] = []
    private var currentLocationWithName: WaypointWithName?
    private let viewModel = TravelViewModel()
    let routeSourceID = "route-source"
    let routeLayerID = "route-layer"
    private let gpsStatusChecker = GpsStatusChecker()
    private var leadingConstraint: NSLayoutConstraint?
    private var trailingConstraint: NSLayoutConstraint?
    private var centerYConstraint: NSLayoutConstraint?

    @IBOutlet weak var drawRouteButton: UIButton!
    @IBOutlet weak var sWAypoints: UIButton!

    var directNavigation = false
    var favouriteNavigation = false
    let backgroundView = UIView()
    @IBOutlet weak var waypointButton: UIButton!

    override func viewDidLoad() {
        super.viewDidLoad()
        initSetup()

        self.mhHolderView.addSubview(mapView)
        self.mhHolderView.bringSubviewToFront(searchEnd)
        self.mhHolderView.bringSubviewToFront(seachStart)
        self.mhHolderView.bringSubviewToFront(searchTableBiew)
        self.mhHolderView.bringSubviewToFront(startNavButton)
        self.mhHolderView.bringSubviewToFront(showLocalitiesButton)
        self.mhHolderView.bringSubviewToFront(saveRoutesButton)
        self.mhHolderView.bringSubviewToFront(stackView)
        self.mhHolderView.bringSubviewToFront(holderView)
        self.mhHolderView.bringSubviewToFront(holderLabel)
        self.mhHolderView.bringSubviewToFront(filtersViewHolder)
        self.mhHolderView.bringSubviewToFront(addedWaypointsViewHolder)
        
        setupBackButton()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        let topInset = view.safeAreaInsets.top
        let bottomInset = view.safeAreaInsets.bottom
        
        // 56 = back button height (40) + padding (8+8)
        searchTopConstraint.constant = topInset + 56
        stackViewBottomConstraint.constant = bottomInset + 12
    }
    
    private func setupBackButton() {
        let backButton = UIButton(type: .system)
        backButton.setImage(UIImage(systemName: "chevron.left")?.withConfiguration(
            UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold)
        ), for: .normal)
        backButton.tintColor = .black
        backButton.backgroundColor = .white
        backButton.layer.cornerRadius = 20
        backButton.layer.shadowColor = UIColor.black.cgColor
        backButton.layer.shadowOpacity = 0.15
        backButton.layer.shadowOffset = CGSize(width: 0, height: 2)
        backButton.layer.shadowRadius = 4
        backButton.translatesAutoresizingMaskIntoConstraints = false
        backButton.addTarget(self, action: #selector(backButtonTapped), for: .touchUpInside)

        mhHolderView.addSubview(backButton)
        mhHolderView.bringSubviewToFront(backButton)

        NSLayoutConstraint.activate([
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            backButton.widthAnchor.constraint(equalToConstant: 40),
            backButton.heightAnchor.constraint(equalToConstant: 40)
        ])
    }

    @objc private func backButtonTapped() {
        if let nav = navigationController {
            nav.popViewController(animated: true)
        } else {
            dismiss(animated: true)
        }
    }


    @objc func orientationChanged() {
        if UIDevice.current.orientation.isLandscape == true {
            adjustMapViewFrame(false)
        } else if UIDevice.current.orientation.isPortrait == true {
            adjustMapViewFrame(true)
        }
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func adjustMapViewFrame(_ isLandscape: Bool) {
        mhHolderView.translatesAutoresizingMaskIntoConstraints = false

        seachStart.isHidden = !isLandscape
        searchEnd.isHidden = !isLandscape
        stackView.isHidden = !isLandscape

        if isLandscape {
            NSLayoutConstraint.deactivate(landscapeConstraints)
            mhHolderView.frame = view.bounds
        }

        updateBackgroundViewConstraints(isLandscape: isLandscape)
    }

    private func updateBackgroundViewConstraints(isLandscape: Bool) {
        [leadingConstraint, trailingConstraint, centerYConstraint].forEach { $0?.isActive = false }

        let navigationView = navigationViewController?.navigationView
        guard let navView = navigationView else { return }

        if isLandscape {
            leadingConstraint = backgroundView.leadingAnchor.constraint(equalTo: navView.leadingAnchor)
            trailingConstraint = backgroundView.trailingAnchor.constraint(equalTo: navView.trailingAnchor)
            centerYConstraint = backgroundView.centerYAnchor.constraint(equalTo: navView.topAnchor, constant: 185)
        } else {
            let isLandscapeRight = UIDevice.current.orientation == .landscapeRight
            leadingConstraint = backgroundView.leadingAnchor.constraint(equalTo: navView.leadingAnchor)
            trailingConstraint = isLandscapeRight
                ? backgroundView.trailingAnchor.constraint(equalTo: backgroundView.leadingAnchor, constant: 300)
                : backgroundView.trailingAnchor.constraint(equalTo: navView.leadingAnchor, constant: navView.frame.width / 2.5)
            centerYConstraint = backgroundView.centerYAnchor.constraint(equalTo: navView.centerYAnchor)
        }

        NSLayoutConstraint.activate([
            leadingConstraint!,
            trailingConstraint!,
            centerYConstraint!,
            backgroundView.heightAnchor.constraint(equalToConstant: 70)
        ])

        setupBackgroundSubviews()
    }

    private func setupBackgroundSubviews() {
        NSLayoutConstraint.activate([
            imageView.leadingAnchor.constraint(equalTo: backgroundView.leadingAnchor),
            imageView.centerYAnchor.constraint(equalTo: backgroundView.centerYAnchor),
            imageView.widthAnchor.constraint(equalToConstant: 80),
            imageView.heightAnchor.constraint(equalToConstant: 60),

            label.leadingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: 10),
            label.trailingAnchor.constraint(equalTo: backgroundView.trailingAnchor, constant: -10),
            label.centerYAnchor.constraint(equalTo: backgroundView.centerYAnchor)
        ])
    }
    
    private func preloadRouteFromDetailsIfNeeded() {
        guard let route = routeFromDetails, !route.waypoints.isEmpty else { return }

        let mappedPoints = viewModel.mapRoutePointsToWaypointWithName(route.waypoints)

        guard !mappedPoints.isEmpty else { return }

        selectedLocationStart = nil
        selectedLocationEnd = nil
        localityImageEnd = nil

        if let lastPoint = mappedPoints.last {
            searchEnd.searchTextField.text = lastPoint.name
            localityImageEnd = lastPoint.image
        }

        if mappedPoints.count > 1 {
            waypointsWithNamesAdded = Array(mappedPoints.dropLast())
            wayPointsAditionalyAded = waypointsWithNamesAdded.map {
                Waypoint(
                    coordinate: LocationCoordinate2D(
                        latitude: $0.waypoint.lat,
                        longitude: $0.waypoint.lon
                    )
                )
            }
        } else {
            waypointsWithNamesAdded.removeAll()
            wayPointsAditionalyAded.removeAll()
        }

        let last = mappedPoints[mappedPoints.count - 1]
        selectedLocationEnd = LocalManager.shared.allLocations.first {
            $0.id == last.id
        } ?? LocalManager.shared.allLocations.filterLocations(
            byPoint: last.waypoint.lat,
            lon: last.waypoint.lon
        ).first

        stackView.isHidden = false
        counterLabel.text = String(waypointsWithNamesAdded.count)
    }

    private func showSubcategoriesIfNeeded(at index: Int) {
        guard buttonBack.isHidden else { return }

        let selectedCategory = filterCellData[index]
        if selectedCategory.subcategory.count != 1 {
            isShowingSubcategories = true

            var subcategoryData: [DataModel] = []
            for i in 0..<selectedCategory.subcategory.count {
                let subcategory = DataModel(
                    category: selectedCategory.subcategory[i],
                    categoryEng: selectedCategory.subcategoryEng[i],
                    categoryLat: selectedCategory.subcategoryLat[i],
                    subcategory: [],
                    subcategotyLat: [],
                    subcategoryEng: [],
                    expanded: false,
                    categoryImageData: "",
                    imageData: []
                )
                subcategoryData.append(subcategory)
            }

            buttonBack.isHidden = false
            filterSelected.removeAll()
            for _ in subcategoryData {
                filterSelected.append(false)
            }

            filterViewLabel.text = buttonBack.isHidden
                ? LocalizationManager.shared.localizeString(localizableString: "getChooseLocalitiesNavigationText")
                : LocalizationManager.shared.localizeString(localizableString: "getSubcategoryPickText")

            filterCellData = subcategoryData
            filterViewTableView.reloadData()
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if tableView == searchTableBiew {
            let cell = UITableViewCell()
            cell.textLabel?.text = filteredData[indexPath.row]
            cell.textLabel?.font = UIFont.systemFont(ofSize: 17)
            return cell
        } else if tableView == addedWaypointsTableView {
            let cell = UITableViewCell()
            cell.textLabel?.text = setHolder[indexPath.row].name

            let imageView = UIImageView(image: UIImage(systemName: "trash.fill"))
            imageView.tintColor = .red
            imageView.translatesAutoresizingMaskIntoConstraints = false
            cell.contentView.addSubview(imageView)

            NSLayoutConstraint.activate([
                imageView.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -16),
                imageView.centerYAnchor.constraint(equalTo: cell.contentView.centerYAnchor),
                imageView.widthAnchor.constraint(equalToConstant: 24),
                imageView.heightAnchor.constraint(equalToConstant: 24)
            ])
            return cell
        } else {
            let cell = filterViewTableView.dequeueReusableCell(withIdentifier: "filterTableCell", for: indexPath) as! CategoriesInNavigationTableViewCell
            cell.selectionStyle = .none

            if UserDefaultsManager.language == "sr-Latn" {
                cell.categoryNameLabel.text = filterCellData[indexPath.row].categoryLat
            } else if UserDefaultsManager.language == "en" {
                cell.categoryNameLabel.text = filterCellData[indexPath.row].categoryEng
            } else {
                cell.categoryNameLabel.text = filterCellData[indexPath.row].category
            }

            let imageName = filterSelected[indexPath.row] ? "checkmark.square" : "squareshape"
            cell.checkButton.setImage(UIImage(systemName: imageName), for: .normal)
            cell.arrowButton.isHidden = filterCellData[indexPath.row].subcategory.count == 1 || filterCellData[indexPath.row].subcategory.count == 0
            cell.delegate = self

            return cell
        }
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if tableView == searchTableBiew {
            return filteredData.count
        } else if tableView == addedWaypointsTableView {
            return setHolder.count
        } else {
            return filterCellData.count
        }
    }

    func getAnnotationsForNavigation(categories: [String], withAccessibility: Bool = false, callback: @escaping ([Locality]) -> Void) {
        let storedLocalities = LocalManager.shared.allLocations
        var localities = [Locality]()

        for category in categories {
            let filteredLocalities = storedLocalities.filter { locality in
                let matchesText =
                    locality.subcat.contains { $0.lowercased().contains(category.lowercased()) } ||
                    locality.category.contains { $0.lowercased().contains(category.lowercased()) }
                let isAccessible = !withAccessibility || locality.isAccessible

                return matchesText && isAccessible
            }
            localities.append(contentsOf: filteredLocalities)
        }

        callback(localities)
    }

    func setupLandscapeConstraints() {
        landscapeConstraints = [
            mhHolderView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 0),
            mhHolderView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: 0),
            mhHolderView.topAnchor.constraint(equalTo: view.topAnchor, constant: 0),
            mhHolderView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: 0)
        ]
    }

    func showHighlightedView() {
        overlayView = UIView(frame: self.view.bounds)
        overlayView.backgroundColor = UIColor.black.withAlphaComponent(0.5)

        self.mhHolderView.addSubview(overlayView)
        self.mhHolderView.bringSubviewToFront(filtersViewHolder)
        overlayView.alpha = 0
        filtersViewHolder.alpha = 0

        UIView.animate(withDuration: 0.3) {
            self.overlayView.alpha = 1
            self.filtersViewHolder.alpha = 1
        }
    }

    func dismissOverlay() {
        UIView.animate(withDuration: 0.3, animations: {
            self.overlayView.alpha = 0
            self.filtersViewHolder.alpha = 0
        }) { _ in
            self.overlayView.removeFromSuperview()
        }
    }

    private func initSetup() {
        holderView.isHidden = true
        stackView.isHidden = true
        addbtn.layer.cornerRadius = 5
        searchEnd.delegate = self
        seachStart.delegate = self
        searchTableBiew.dataSource = self
        searchTableBiew.delegate = self
        addedWaypointsTableView.delegate = self
        addedWaypointsTableView.dataSource = self
        setupLandscapeConstraints()
        searchTableBiew.isHidden = true
        filterViewTableView.delegate = self
        filterViewTableView.dataSource = self
        filterViewLabel.text = LocalizationManager.shared.localizeString(localizableString: "getChooseLocalitiesNavigationText")

        filterViewBottomLabel.text = LocalizationManager.shared.localizeString(localizableString: "getRadiusText")
        filterViewTableView.register(UINib(nibName: "CategoriesInNavigationTableViewCell", bundle: nil), forCellReuseIdentifier: "filterTableCell")
        holderView.layoutMargins = UIEdgeInsets(top: 10, left: 10, bottom: 0, right: 10)
        holderView.isLayoutMarginsRelativeArrangement = true
        gpsStatusChecker.listener = self

        gpsStatusChecker.onLocation = { [weak self] location in
            guard let self, !self.didCenterOnAppear else { return }
            self.didCenterOnAppear = true

            self.currentLatitude = location.coordinate.latitude
            self.currentLongitude = location.coordinate.longitude

            DispatchQueue.main.async {
                self.mapView.mapboxMap.setCamera(to: CameraOptions(center: location.coordinate, zoom: 14))
            }

            let geocoder = CLGeocoder()
            geocoder.reverseGeocodeLocation(location) { placemarks, error in
                if let placemark = placemarks?.first, let name = placemark.name {
                    DispatchQueue.main.async {
                        self.seachStart.text = name + " , " + (placemark.locality ?? "")
                    }
                }
            }
        }

        let button = UIButton(type: .custom)
        button.setTitle("", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = .clear
        button.translatesAutoresizingMaskIntoConstraints = false

        if let image = UIImage(named: "x")?.withRenderingMode(.alwaysTemplate) {
            button.setImage(image, for: .normal)
            button.tintColor = UIColor.systemGray5
        }

        button.addTarget(self, action: #selector(closeButtonTapped), for: .touchUpInside)
        holderView.addSubview(button)

        NSLayoutConstraint.activate([
            button.topAnchor.constraint(equalTo: holderView.topAnchor, constant: 16),
            button.trailingAnchor.constraint(equalTo: holderView.trailingAnchor, constant: -16),
            button.widthAnchor.constraint(equalToConstant: 40),
            button.heightAnchor.constraint(equalToConstant: 40)
        ])

        filterViewButton.setCustomFont(title: LocalizationManager.shared.localizeString(localizableString: "getSaveText"), for: .normal)
        buttonBack.isHidden = true

        mapinit()
        NotificationCenter.default.addObserver(self, selector: #selector(orientationChanged), name: UIDevice.orientationDidChangeNotification, object: nil)

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        iProgressHUD.sharedInstance().attachProgress(toView: self.view)
        view.updateCaption(text: LocalizationManager.shared.localizeString(localizableString: "loadingText"))
        mapView.addGestureRecognizer(tapGesture)

        filterViewBar.maximumValue = 150
        filterViewBar.minimumValue = 0
        filterViewBar.value = 50

        kmLabel.text = "50" + LocalizationManager.shared.localizeString(localizableString: "getKMText")
        filterViewBar.addTarget(self, action: #selector(sliderValueChanged(_:)), for: .valueChanged)

        filtersViewHolder.isHidden = true

        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(imageTapped(_:)))
        imageView.isUserInteractionEnabled = true
        imageView.addGestureRecognizer(tapGestureRecognizer)

        addedWaypointsViewHolder.layer.cornerRadius = 10
        stackView.isHidden = !directNavigation && !favouriteNavigation
        addedWaypoitstitleLabel.text = LocalizationManager.shared.localizeString(localizableString: "waypointsFilterTitle")
        sWAypoints.layer.cornerRadius = 5
        sWAypoints.setCustomFont(title: LocalizationManager.shared.localizeString(localizableString: "getSaveText"), for: .normal)
        addedWaypointsViewHolder.isHidden = true
        
        preloadRouteFromDetailsIfNeeded()

        if directNavigation == true {
            calculateRoute()
            if let locEnd = selectedLocationEnd {
                searchEnd.searchTextField.text = Utils().getDisplayName(location: locEnd)
            }
        }

        if favouriteNavigation == true {
            for i in savedRoute.points {
                waypointsArray.append(
                    Waypoint(
                        coordinate: LocationCoordinate2D(
                            latitude: i.waypoint.lat,
                            longitude: i.waypoint.lon
                        )
                    )
                )
            }

            if savedRoute.points.count > 2 {
                wayPointsAditionalyAded = savedRoute.points.dropFirst().dropLast().map { point in
                    Waypoint(
                        coordinate: LocationCoordinate2D(
                            latitude: point.waypoint.lat,
                            longitude: point.waypoint.lon
                        )
                    )
                }

                waypointsWithNamesAdded = Array(savedRoute.points.dropFirst().dropLast())
            }

            calculateRoute()

            if let locEnd = selectedLocationEnd {
                searchEnd.searchTextField.text = Utils().getDisplayName(location: locEnd)
            }
        }
    }

    @objc func imageTapped(_ sender: UITapGestureRecognizer) {
        self.dismiss(animated: true)
        performSegue(withIdentifier: "toLocalityNav", sender: nil)
    }

    @objc func sliderValueChanged(_ sender: UISlider) {
        kmLabel.text = String(format: "%.0f", sender.value) + LocalizationManager.shared.localizeString(localizableString: "getKMText")
    }

    @objc func handleTap(_ sender: UITapGestureRecognizer) {
        searchTableBiew.isHidden = true
        view.endEditing(true)
        filtersViewHolder.isHidden = true
    }

    @objc func closeButtonTapped() {
        holderView.isHidden = true
    }

    private func mapinit() {
        let uri = StyleURI(rawValue: Constants.MAP_STYLE)

        let centerCoordinate = CLLocationCoordinate2D(latitude: 40.7128, longitude: -74.0060)
        let options = MapInitOptions(
            cameraOptions: CameraOptions(center: centerCoordinate, zoom: 9.0),
            styleURI: uri
        )

        mapView = MapView(frame: mhHolderView.bounds, mapInitOptions: options)
        mapView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        mapView.isUserInteractionEnabled = true
        mapView.setupUserLocationPuck()

        pointAnnotationManager = mapView.annotations.makePointAnnotationManager()
        pointAnnotationManager!.delegate = self

        let width = Constants.serbiaNorthEast.longitude - Constants.serbiaSouthWest.longitude
        let height = Constants.serbiaNorthEast.latitude - Constants.serbiaSouthWest.latitude
        let expansionWidth = width * 0.15
        let expansionHeight = height * 0.15

        let expandedSouthWest = CLLocationCoordinate2D(
            latitude: Constants.serbiaSouthWest.latitude - expansionHeight,
            longitude: Constants.serbiaSouthWest.longitude - expansionWidth
        )
        let expandedNorthEast = CLLocationCoordinate2D(
            latitude: Constants.serbiaNorthEast.latitude + expansionHeight,
            longitude: Constants.serbiaNorthEast.longitude + expansionWidth
        )

        let bounds = CoordinateBounds(
            southwest: expandedSouthWest,
            northeast: expandedNorthEast
        )

        mapView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(currentDestinationTextFieldTapped)))
        try? mapView.mapboxMap.setCameraBounds(with: CameraBoundsOptions(bounds: bounds))
    }

    @objc func currentDestinationTextFieldTapped() {
        searchTableBiew.isHidden = true
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        gpsStatusChecker.stopMonitoring()
    }

    func localise() {
        var settingServices: SettingsService {
            SettingsServiceFactory.getInstance(storageType: .persistent)
        }
        settingServices.set(key: MapboxCommonSettings.language, value: Constants().getMapLanguage())
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        selectedLocationStart = nil
        searchTableBiew.isHidden = true

        designs.setupButtons(
            drawRouteButton: drawRouteButton,
            saveRoutesButton: saveRoutesButton,
            startNavButton: startNavButton,
            waypointButton: waypointButton,
            showLocalitiesButton: showLocalitiesButton,
            counterLabel: counterLabel
        )

        filterViewTableView.reloadData()

        if directNavigation == false && favouriteNavigation == false && routeFromDetails == nil {
            searchEnd.setAttributedPlaceholder("")
            selectedLocationEnd = nil
            stackView.isHidden = true
        }

        seachStart.setAttributedPlaceholder("")
        holderView.isHidden = true
        filterViewButton.setCustomFont(title: LocalizationManager.shared.localizeString(localizableString: "getSaveText"), for: .normal)
        searchEnd.placeholder = LocalizationManager.shared.localizeString(localizableString: "enterDestinationPlaceholder")
        seachStart.placeholder = LocalizationManager.shared.localizeString(localizableString: "enterStartingPointPlaceholder")
        addbtn.setCustomFont(title: LocalizationManager.shared.localizeString(localizableString: "getAddToRoute"), for: .normal)

        startNavButton.isHidden = !gpsStatusChecker.checkGpsStatus()

        didCenterOnAppear = false
        gpsStatusChecker.startMonitoring()
        counterLabel.text = String(waypointsWithNamesAdded.count)
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if tableView == searchTableBiew {
            guard indexPath.row < filteredData.count else {
                return
            }

            let selectedLocation = filteredData[indexPath.row]

            if didSelectSearchForStartingPoint {
                seachStart.endEditing(true)
                seachStart.searchTextField.text = selectedLocation
                selectedLocationStart = viewModel.getSelectedLocation(selectedLocationText: seachStart.searchTextField.text ?? "")
                searchTableBiew.reloadData()
            } else {
                searchEnd.endEditing(true)
                searchEnd.searchTextField.text = selectedLocation
                selectedLocationEnd = viewModel.getSelectedLocation(selectedLocationText: searchEnd.searchTextField.text ?? "")

                if selectedLocationEnd?.images.isEmpty ?? true {
                    localityImageEnd = ""
                } else {
                    localityImageEnd = selectedLocationEnd?.images[0] ?? Constants.DEFAULT_IMAGE
                }

                searchTableBiew.reloadData()
            }

            searchTableBiew.isHidden = true

            if selectedLocationEnd != nil {
                searchTableBiew.isHidden = true
                stackView.isHidden = false
            }
        } else if tableView == addedWaypointsTableView {
            setHolder.remove(at: indexPath.row)
            addedWaypointsTableView.reloadData()
        } else {
            showSubcategoriesIfNeeded(at: indexPath.row)
        }
    }

    private func showLocationsWithiBoundsWithFilters(locationModels: [Locality]) -> [Locality] {
        let filteredLocationModels = locationModels.filter { location in
            stringFilters.contains(location.primaryCategory) ||
            location.subcat.contains { subcategory in
                stringFilters.contains(subcategory)
            }
        }
        return filteredLocationModels
    }

    @IBAction func useFiltersButtonClick(_ sender: Any) {
        if let locEnd = selectedLocationEnd {
            let myLocation = CLLocationCoordinate2D(latitude: currentLatitude ?? 0.0, longitude: currentLongitude ?? 0.0)
            let destionation = CLLocationCoordinate2D(latitude: locEnd.lat, longitude: locEnd.lon)

            if let locStart = selectedLocationStart {
                let currentLocation = CLLocationCoordinate2D(latitude: locStart.lat, longitude: locStart.lon)
                let proximityAnnotations = viewModel.getProximityAnnotations(
                    start: Point(currentLocation),
                    end: Point(destionation),
                    oneMore: Point(myLocation),
                    radius: Double(filterViewBar.value)
                )
                addAnnotations(proximityAnnotations.0, tolls: proximityAnnotations.1)
            } else {
                let proximityAnnotations = viewModel.getProximityAnnotationsForTwoLocations(
                    start: Point(myLocation),
                    end: Point(destionation),
                    radius: Double(filterViewBar.value)
                )
                addAnnotations(showLocationsWithiBoundsWithFilters(locationModels: proximityAnnotations.0), tolls: proximityAnnotations.1)
            }
        }

        dismissOverlay()
        filtersViewHolder.isHidden = true
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "toLocalityNav" {
            if let viewController = segue.destination as? LocationDescriptionViewController {
                viewController.id = currentLocationWithName?.id ?? ""
            }
        }

        if segue.identifier == "toRegFromTravel" {
            if let viewController = segue.destination as? RegisterViewController {
                viewController.regFlag = registration
            }
        }
    }

    func onGpsEnabled() {
        print("GPS is enabled")
        DispatchQueue.main.async {
            self.startNavButton.isHidden = false
        }
    }

    func onGpsDisabled() {
        print("GPS is disabled")
        DispatchQueue.main.async {
            self.startNavButton.isHidden = true

            let status = CLLocationManager.authorizationStatus()
            guard status == .denied || status == .restricted else { return }
            guard self.presentedViewController == nil else { return }

            let alert = UIAlertController(
                title: "Location Access Denied",
                message: "Please grant location access in the Settings app to use this feature.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
            self.present(alert, animated: true, completion: nil)
        }
    }

    @IBAction func filterBackButton(_ sender: Any) {
        if isShowingSubcategories {
            isShowingSubcategories = false
            buttonBack.isHidden = true
            filterSelected.removeAll()
            filterCellData = CategoryData().items

            for _ in filterCellData {
                filterSelected.append(false)
            }

            filterViewTableView.reloadData()
        }

        filterViewLabel.text = buttonBack.isHidden
            ? LocalizationManager.shared.localizeString(localizableString: "getChooseLocalitiesNavigationText")
            : LocalizationManager.shared.localizeString(localizableString: "getSubcategoryPickText")
    }

    @IBAction func saveWaypointsClicked(_ sender: Any) {
        waypointsWithNamesAdded = setHolder
        addedWaypointsTableView.reloadData()
        addedWaypointsViewHolder.isHidden = true
        counterLabel.text = String(waypointsWithNamesAdded.count)
    }

    func showCustomAlert() {
        let alertView = CustomAlertView()
        alertView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(alertView)

        if savedRoute.id != "" {
            alertView.setText(savedRoute.name)
        }

        NSLayoutConstraint.activate([
            alertView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            alertView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            alertView.widthAnchor.constraint(equalToConstant: 300),
            alertView.heightAnchor.constraint(equalToConstant: 200)
        ])

        alertView.onSave = { inputText in
            self.createOrUpdateRoute(name: inputText, isNew: !self.shouldUpdateExistingRoute())
            alertView.removeFromSuperview()
        }

        alertView.onCancel = {
            alertView.removeFromSuperview()
        }
    }

    private func createOrUpdateRoute(name: String, isNew: Bool) {
        setupArrays()

        guard let routeId = isNew ? UUID().uuidString : savedRoute.id else {
            showToast(message: LocalizationManager.shared.localizeString(localizableString: "save_error"))
            return
        }

        let route = SavedRoute(id: routeId, name: name, routePoints: waypointsWithNames.toRoutePoints())

        Task {
            do {
                if isNew {
                    try await NetworkService.shared.saveRoute(route: route)
                } else {
                    try await NetworkService.shared.updateRoute(
                        userId: UserDefaultsManager.userID,
                        route: route,
                        routeID: routeId
                    )
                }

                showToast(message: LocalizationManager.shared.localizeString(localizableString: "getSaved"))
            } catch {
                showToast(message: LocalizationManager.shared.localizeString(localizableString: "save_error"))
            }
        }
    }

    private func shouldUpdateExistingRoute() -> Bool {
        return savedRoute.id != nil &&
            savedRoute.id != "" &&
            savedRoute.points.dropFirst().dropLast() == waypointsWithNamesAdded
    }

    @IBAction func saveRouteClick(_ sender: Any) {
        if UserDefaultsManager.logedIn {
            showCustomAlert()
        } else {
            showRegAlert()
        }
    }

    private func showRegAlert() {
        let appearance = SCLAlertView.SCLAppearance(
            kTitleFont: UIFont(name: "HelveticaNeue", size: 20)!,
            kTextFont: UIFont(name: "HelveticaNeue", size: 14)!,
            kButtonFont: UIFont(name: "HelveticaNeue-Bold", size: 14)!,
            showCloseButton: false,
            showCircularIcon: false,
            shouldAutoDismiss: true,
            circleBackgroundColor: Constants.defaultColor
        )

        alertView = SCLAlertView(appearance: appearance)

        alertView.addButton(
            LocalizationManager.shared.localizeString(localizableString: "new_user"),
            backgroundColor: Constants.greenColor,
            target: self,
            selector: #selector(self.log)
        )

        alertView.addButton(
            LocalizationManager.shared.localizeString(localizableString: "used_app"),
            backgroundColor: Constants.defaultColor,
            target: self,
            selector: #selector(self.reg)
        )

        alertView.showInfo(
            LocalizationManager.shared.localizeString(localizableString: "option_unavailable"),
            subTitle: LocalizationManager.shared.localizeString(localizableString: "to_countinue")
        )

        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            self.alertView.hideView()
        }
    }

    @IBAction func showLocalityClicked(_ sender: Any) {
        showHighlightedView()
        filtersViewHolder.isHidden = false
    }

    @objc func reg() {
        registration = true
        self.performSegue(withIdentifier: "toRegFromTravel", sender: nil)
    }

    @objc func log() {
        registration = false
        self.performSegue(withIdentifier: "toRegFromTravel", sender: nil)
    }

    @IBAction func waypointsClicked(_ sender: Any) {
        setHolder = waypointsWithNamesAdded
        counterLabel.text = String(waypointsWithNamesAdded.count)
        addedWaypointsTableView.reloadData()

        if addedWaypointsViewHolder.isHidden {
            addedWaypointsViewHolder.isHidden = false
            self.mhHolderView.bringSubviewToFront(self.addedWaypointsViewHolder)
        }
    }

    @IBAction func drawRouteClicked(_ sender: Any) {
        calculateRoute()
    }

    @IBAction func startNavClicked(_ sender: Any) {
        startNavigation()
    }

    private func setupNavigationUI(navController: NavigationViewController) {
        backgroundView.backgroundColor = .white
        backgroundView.layer.cornerRadius = 10
        backgroundView.translatesAutoresizingMaskIntoConstraints = false

        let imageViewRight = UIImageView()
        imageViewRight.image = UIImage(named: "mts_pin")
        imageViewRight.translatesAutoresizingMaskIntoConstraints = false
        imageViewRight.contentMode = .scaleToFill

        imageView.image = UIImage(named: "mts_holder")
        imageView.translatesAutoresizingMaskIntoConstraints = false

        Task {
            NetworkService.shared.downloadImage(from: waypointsWithNames[1].image ?? "") { img, err in
                if err != nil {
                    self.imageView.image = UIImage(named: "mts_holder")!
                    return
                } else {
                    self.imageView.image = img
                }
            }
        }

        leadingConstraint = backgroundView.leadingAnchor.constraint(equalTo: navController.navigationView.leadingAnchor, constant: 0)
        trailingConstraint = backgroundView.trailingAnchor.constraint(equalTo: navController.navigationView.trailingAnchor, constant: 0)
        centerYConstraint = backgroundView.centerYAnchor.constraint(equalTo: navController.navigationView.topAnchor, constant: 185)

        label.textColor = .black
        label.text = LocalizationManager.shared.localizeString(localizableString: "nextDestionationText") + "\n" + waypointsWithNames[1].name
        label.numberOfLines = 4
        label.translatesAutoresizingMaskIntoConstraints = false

        navController.navigationView.addSubview(backgroundView)
        backgroundView.addSubview(imageView)
        backgroundView.addSubview(label)
        backgroundView.addSubview(imageViewRight)

        NSLayoutConstraint.activate([
            leadingConstraint!,
            trailingConstraint!,
            centerYConstraint!,
            backgroundView.heightAnchor.constraint(equalToConstant: 70)
        ])

        NSLayoutConstraint.activate([
            imageView.leadingAnchor.constraint(equalTo: backgroundView.leadingAnchor, constant: 0),
            imageView.centerYAnchor.constraint(equalTo: backgroundView.centerYAnchor),
            imageView.widthAnchor.constraint(equalToConstant: 80),
            imageView.heightAnchor.constraint(equalToConstant: 60)
        ])

        NSLayoutConstraint.activate([
            imageViewRight.trailingAnchor.constraint(equalTo: backgroundView.trailingAnchor, constant: -10),
            imageViewRight.centerYAnchor.constraint(equalTo: backgroundView.centerYAnchor),
            imageViewRight.widthAnchor.constraint(equalToConstant: 35),
            imageViewRight.heightAnchor.constraint(equalToConstant: 43)
        ])

        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: 10),
            label.trailingAnchor.constraint(equalTo: backgroundView.trailingAnchor, constant: -10),
            label.centerYAnchor.constraint(equalTo: backgroundView.centerYAnchor)
        ])

        setupButtons(navigationView: navController)
    }
    
    private func makeEnglishRouteOptions(waypoints: [Waypoint]) -> NavigationRouteOptions {
        let options = NavigationRouteOptions(waypoints: waypoints)
        options.locale = Locale(identifier: "en")
        return options
    }

    func startNavigation() {
        view.showProgress()

        setupArrays()
        isNavStart = true

        let options = makeEnglishRouteOptions(waypoints: waypointsArray)
        let request = NavigationMapSingleton.shared.mapboxNavigation.routingProvider().calculateRoutes(options: options)

        let voiceController = NavigationMapSingleton.shared.mapboxNavigationProvider.routeVoiceController
        voiceController.speechSynthesizer.muted = false

        Task {
            switch await request.result {
            case .failure:
                self.view.dismissProgress()

            case .success(let navigationRoutes):
                let navigationOptions = NavigationOptions(
                    mapboxNavigation: NavigationMapSingleton.shared.mapboxNavigation,
                    voiceController: voiceController,
                    eventsManager: NavigationMapSingleton.shared.mapboxNavigationProvider.eventsManager()
                )

                self.navigationViewController = NavigationViewController(
                    navigationRoutes: navigationRoutes,
                    navigationOptions: navigationOptions
                )

                setupNavigationUI(navController: navigationViewController!)

                self.view.dismissProgress()

                navigationViewController!.delegate = self
                navigationViewController!.modalPresentationStyle = .fullScreen
                navigationViewController!.routeLineTracksTraversal = true
                self.present(navigationViewController!, animated: true, completion: nil)

                navigationViewController!.navigationMapView?.show(
                    navigationRoutes,
                    routeAnnotationKinds: [.relativeDurationsOnAlternative]
                )
            }
        }

        waypointsArray.removeAll()
        coordinatesForPointsFromAdd.removeAll()
        wayPointsAditionalyAded.removeAll()
    }

    func setupButtons(navigationView: NavigationViewController) {
        let navigationView = navigationView.navigationView

//        let addWaypointButton = UIButton(type: .system)
//        addWaypointButton.setTitle("Add Waypoint", for: .normal)
//        addWaypointButton.backgroundColor = .blue
//        addWaypointButton.setTitleColor(.white, for: .normal)
//        addWaypointButton.layer.cornerRadius = 10
//        addWaypointButton.addTarget(self, action: #selector(addWaypointTapped), for: .touchUpInside)
//        addWaypointButton.translatesAutoresizingMaskIntoConstraints = false
//
//        navigationView.addSubview(addWaypointButton)
//
//        NSLayoutConstraint.activate([
//            addWaypointButton.trailingAnchor.constraint(equalTo: navigationView.trailingAnchor, constant: -20),
//            addWaypointButton.bottomAnchor.constraint(equalTo: navigationView.safeAreaLayoutGuide.bottomAnchor, constant: -80),
//            addWaypointButton.widthAnchor.constraint(equalToConstant: 150),
//            addWaypointButton.heightAnchor.constraint(equalToConstant: 50)
//        ])
    }

    @objc func addWaypointTapped() {
        if let viewController = UIStoryboard(name: "Main", bundle: nil)
            .instantiateViewController(withIdentifier: "FilterVC") as? FilterViewController {

            viewController.modalPresentationStyle = .pageSheet
            viewController.delegate = self

            if let sheet = viewController.sheetPresentationController {
                sheet.detents = [.medium(), .large()]
                sheet.prefersGrabberVisible = true
            }

            self.navigationViewController?.present(viewController, animated: true)
        }
    }

    func addWaypoint(newWaypoint: CLLocationCoordinate2D, name: String) {
        guard let currentNavVC = self.navigationViewController else {
            print("NavigationViewController is not initialized")
            return
        }

        let mapboxNavigation = NavigationMapSingleton.shared.mapboxNavigation

        guard let currentRoute = currentNavVC.navigationRoutes?.mainRoute else {
            print("No active route found")
            return
        }

        guard var waypoints = currentRoute.routeOptions?.waypoints else {
            print("No waypoints found in current route")
            return
        }

        let newWaypointObject = Waypoint(coordinate: newWaypoint, name: name)
        waypoints.insert(newWaypointObject, at: waypoints.count - 1)

        let options = makeEnglishRouteOptions(waypoints: waypointsArray)
        let request = mapboxNavigation.routingProvider().calculateRoutes(options: options)

        Task {
            switch await request.result {
            case .failure(let error):
                print("Failed to update route: \(error.localizedDescription)")

            case .success(let updatedRoutes):
                DispatchQueue.main.async {
                    let navigationOptions = NavigationOptions(
                        mapboxNavigation: mapboxNavigation,
                        voiceController: NavigationMapSingleton.shared.mapboxNavigationProvider.routeVoiceController,
                        eventsManager: NavigationMapSingleton.shared.mapboxNavigationProvider.eventsManager()
                    )

                    let newNavVC = NavigationViewController(
                        navigationRoutes: updatedRoutes,
                        navigationOptions: navigationOptions
                    )

                    self.setupNavigationUI(navController: newNavVC)
                    newNavVC.navigationMapView?.addSubview(self.backgroundView)
                    newNavVC.modalPresentationStyle = .fullScreen

                    currentNavVC.dismiss(animated: false) {
                        self.present(newNavVC, animated: true, completion: nil)
                        self.navigationViewController = newNavVC
                    }
                }
            }
        }
    }

    private func addAnnotations(_ locations: [Locality], tolls: [Toll], to navigationMapView: MapView? = nil) {
        let locationAnnotations = locations.map { createAnnotation(from: $0) }
        let tollAnnotations = tolls.map { createAnnotation(from: $0) }
        let allAnnotations = locationAnnotations + tollAnnotations

        if let navMapView = navigationMapView {
            let navAnnotationManager = navMapView.annotations.makePointAnnotationManager()
            navAnnotationManager.delegate = self
            navAnnotationManager.annotations = allAnnotations
        } else {
            pointAnnotationManager?.annotations.removeAll()
            zoomAnnotations = allAnnotations
            pointAnnotationManager?.annotations = allAnnotations
        }
    }

    private func createAnnotation(from locality: Locality) -> PointAnnotation {
        let coordinate = CLLocationCoordinate2D(latitude: locality.lat, longitude: locality.lon)
        var annotation = PointAnnotation(coordinate: coordinate)

        annotation.image = locality.resolveMapPin()
        annotation.iconAnchor = .bottom
        annotation.iconSize = .maximum(0.45, 0.45)
        annotation.userInfo = userInfoDict(for: locality)

        return annotation
    }

    private func createAnnotation(from toll: Toll) -> PointAnnotation {
        let coordinate = CLLocationCoordinate2D(latitude: toll.lat, longitude: toll.lon)
        var annotation = PointAnnotation(coordinate: coordinate)

        annotation.image = .init(image: UIImage(named: "toll")!, name: toll.nameLat)
        annotation.iconAnchor = .bottom
        annotation.iconSize = .maximum(0.4, 0.4)
        annotation.userInfo = ["name": toll.localizedName]

        return annotation
    }

    private func userInfoDict(for locality: Locality) -> [String: String] {
        var dict: [String: String] = ["name": locality.localizedName]
        if let image = locality.localizedImage {
            dict["image"] = image
        }
        return dict
    }

    func annotationManager(_ manager: AnnotationManager, didDetectTappedAnnotations annotations: [Annotation]) {
        guard annotations.count == 1, let annotation = annotations.first as? PointAnnotation else { return }
        guard !isAnotationSelected else { return }

        isAnotationSelected = true

        if isNavStart == true {
            presentWaypointDetails(for: annotation)
            return
        }

        if annotation.image?.image == UIImage(named: "mts_holder") {
            isAnotationSelected = false
            return
        }

        selectedAnnotation = annotation
        updateHolderView(anot: annotation)
    }

    private func presentWaypointDetails(for annotation: PointAnnotation) {
        guard let viewController = UIStoryboard(name: "Main", bundle: nil)
            .instantiateViewController(withIdentifier: "showWaypointVC") as? ShowWPViewController else {
            isAnotationSelected = false
            return
        }

        viewController.modalPresentationStyle = .pageSheet
        viewController.delegate = self
        viewController.lat = annotation.point.coordinates.latitude
        viewController.lon = annotation.point.coordinates.longitude
        viewController.name = annotation.userInfo?["name"] as? String ?? ""
        viewController.image = annotation.userInfo?["image"] as? String ?? ""

        if let sheet = viewController.sheetPresentationController {
            sheet.detents = [.medium(), .large()]
            sheet.prefersGrabberVisible = true
        }

        navigationViewController?.present(viewController, animated: true) {
            self.isAnotationSelected = false
        }
    }

    private func updateHolderView(anot: PointAnnotation) {
        holderImage.image = nil
        holderView.isHidden = false
        holderLabel.text = anot.userInfo?["name"] as? String ?? ""

        guard let imageURL = anot.userInfo?["image"] as? String else {
            isAnotationSelected = false
            holderImage.image = UIImage(named: "noimg")
            return
        }

        Task {
            NetworkService.shared.downloadImage(from: imageURL) { image, error in
                defer { self.isAnotationSelected = false }

                if let error = error {
                    print("Image load failed: \(error.localizedDescription)")
                    self.holderImage.image = UIImage(named: "noimg")
                } else {
                    self.holderImage.image = image
                }
            }
        }
    }

    @IBAction func xWaypointsClicked(_ sender: Any) {
        addedWaypointsViewHolder.isHidden = true
    }

    @IBAction func adBtnClick(_ sender: Any) {
        guard let annotation = selectedAnnotation else {
            print("No annotation selected.")
            return
        }

        let coordinate = annotation.point.coordinates
        let latitude = coordinate.latitude
        let longitude = coordinate.longitude

        let name = annotation.userInfo?["name"] as? String ?? ""
        let image = annotation.userInfo?["image"] as? String ?? Constants.DEFAULT_IMAGE
        let id = annotation.image?.name ?? ""

        let waypoint = Waypoint(coordinate: coordinate)
        let waypointWithName = WaypointWithName(
            waypoint: CoordinateModel(lat: latitude, lon: longitude),
            name: name,
            image: image,
            id: id
        )

        wayPointsAditionalyAded.append(waypoint)
        coordinatesForPointsFromAdd.append(waypointWithName)
        waypointsWithNamesAdded.append(waypointWithName)

        counterLabel.text = "\(waypointsWithNamesAdded.count)"
        holderView.isHidden = true
    }

    private func setupArrays() {
        waypointsArray.removeAll()
        waypointsWithNames.removeAll()

        let currentLat = currentLatitude ?? 0.0
        let currentLon = currentLongitude ?? 0.0
        let currentCoordinate = LocationCoordinate2D(latitude: currentLat, longitude: currentLon)

        waypointsArray.append(Waypoint(coordinate: currentCoordinate))
        waypointsWithNames.append(
            WaypointWithName(
                waypoint: CoordinateModel(lat: currentLat, lon: currentLon),
                name: seachStart.text ?? ""
            )
        )

        if let locStart = selectedLocationStart {
            let startCoordinate = LocationCoordinate2D(latitude: locStart.lat, longitude: locStart.lon)
            waypointsArray.append(Waypoint(coordinate: startCoordinate))
            waypointsWithNames.append(
                WaypointWithName(
                    waypoint: CoordinateModel(lat: locStart.lat, lon: locStart.lon),
                    name: seachStart.text ?? ""
                )
            )
        }

        waypointsArray.append(contentsOf: wayPointsAditionalyAded)
        waypointsWithNames.append(contentsOf: waypointsWithNamesAdded)

        if let locEnd = selectedLocationEnd {
            let endCoordinate = LocationCoordinate2D(latitude: locEnd.lat, longitude: locEnd.lon)
            waypointsArray.append(Waypoint(coordinate: endCoordinate))
            waypointsWithNames.append(
                WaypointWithName(
                    waypoint: CoordinateModel(lat: locEnd.lat, lon: locEnd.lon),
                    name: searchEnd.text ?? "",
                    image: localityImageEnd ?? Constants.DEFAULT_IMAGE,
                    id: locEnd.id
                )
            )
        } else if let route = routeFromDetails,
                  let lastPoint = route.waypoints.sorted(by: { $0.order < $1.order }).last {
            let endCoordinate = LocationCoordinate2D(latitude: lastPoint.latitude, longitude: lastPoint.longitude)
            waypointsArray.append(Waypoint(coordinate: endCoordinate))
            waypointsWithNames.append(
                WaypointWithName(
                    waypoint: CoordinateModel(lat: lastPoint.latitude, lon: lastPoint.longitude),
                    name: lastPoint.name,
                    image: lastPoint.imageUrl,
                    id: lastPoint.id
                )
            )
        }
    }
}

extension TravelViewController: AnnotationInteractionDelegate {
    func calculateRoute() {
        setupArrays()

        let options = makeEnglishRouteOptions(waypoints: waypointsArray)
        let request = NavigationMapSingleton.shared.mapboxNavigation.routingProvider().calculateRoutes(options: options)

        Task {
            switch await request.result {
            case .failure(let error):
                print(error.localizedDescription)

            case .success(let navigationRoutes):
                var locationAnotations = [Locality]()

                drawRoute(route: navigationRoutes.mainRoute.route)

                if favouriteNavigation == true {
                    // keep existing behavior
                } else {
                    for i in waypointsWithNames.dropFirst() {
                        let filteredLocations = LocalManager.shared.allLocations.filterLocations(byPoint: i.waypoint.lat, lon: i.waypoint.lon).first
                        if let safeLocation = filteredLocations {
                            locationAnotations.append(safeLocation)
                        }
                    }

                    for i in waypointsWithNamesAdded {
                        let filteredLocations = LocalManager.shared.allLocations.filterLocations(byPoint: i.waypoint.lat, lon: i.waypoint.lon).first
                        if let safeLocation = filteredLocations {
                            locationAnotations.append(safeLocation)
                        }
                    }
                }

                addAnnotations(locationAnotations, tolls: [])
                locationAnotations.removeAll()
            }
        }
    }

    func addMockAnotations(points: [WaypointWithName]) {
        self.pointAnnotationManager?.annotations.removeAll()

        var anotation = [PointAnnotation]()
        for i in points {
            var pointAnnotation = PointAnnotation(
                coordinate: CLLocationCoordinate2D(
                    latitude: i.waypoint.lat,
                    longitude: i.waypoint.lon
                )
            )
        }

        pointAnnotationManager!.annotations = anotation
    }

    func drawRoute(route: Route) {
        guard let routeGeometry = route.shape?.coordinates else { return }

        var layer = LineLayer(id: routeLayerID, source: routeSourceID)

        if mapView.mapboxMap.layerExists(withId: routeLayerID) {
            try? mapView.mapboxMap.removeLayer(withId: routeLayerID)
        }

        if mapView.mapboxMap.sourceExists(withId: routeSourceID) {
            try? mapView.mapboxMap.removeSource(withId: routeSourceID)
        }

        let lineString = LineString(routeGeometry)
        let feature = Feature(geometry: .lineString(lineString))
        let featureCollection = FeatureCollection(features: [feature])

        var source = GeoJSONSource(id: routeSourceID)
        source.data = .featureCollection(featureCollection)

        try? mapView.mapboxMap.addSource(source)

        layer.lineColor = .constant(.init(UIColor.blue))
        layer.lineWidth = .constant(5.0)
        try? mapView.mapboxMap.addLayer(layer)

        let coordinates = routeGeometry.map {
            CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude)
        }

        guard let firstCoordinate = coordinates.first else { return }

        var minLat = firstCoordinate.latitude
        var maxLat = firstCoordinate.latitude
        var minLng = firstCoordinate.longitude
        var maxLng = firstCoordinate.longitude

        for coordinate in coordinates {
            minLat = min(minLat, coordinate.latitude)
            maxLat = max(maxLat, coordinate.latitude)
            minLng = min(minLng, coordinate.longitude)
            maxLng = max(maxLng, coordinate.longitude)
        }

        let centerLat = (minLat + maxLat) / 2
        let centerLng = (minLng + maxLng) / 2
        let centerCoordinate = CLLocationCoordinate2D(latitude: centerLat, longitude: centerLng)

        let latDelta = maxLat - minLat
        let lngDelta = maxLng - minLng
        let maxDelta = max(latDelta, lngDelta)

        let zoomLevel = log2(360 / maxDelta) - 1.0

        let cameraOptions = CameraOptions(
            center: centerCoordinate,
            zoom: CGFloat(zoomLevel),
            bearing: nil,
            pitch: nil
        )

        mapView.mapboxMap.setCamera(to: cameraOptions)
    }

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        let searchTextNormalized = normalizeText(searchText)

        let filteredData = LocalManager.shared.allLocations.filter { item in
            let nameCirNormalized = normalizeText(item.nameCir)
            let nameLatNormalized = normalizeText(item.nameLat)
            let nameEngNormalized = normalizeText(item.nameEng)

            return nameCirNormalized.contains(searchTextNormalized) ||
                nameLatNormalized.contains(searchTextNormalized) ||
                nameEngNormalized.contains(searchTextNormalized)
        }

        if Constants().userDefLangugaeKey == "sr-Latn" {
            self.filteredData = filteredData.map { $0.nameLat.uppercased() }.sorted { $0.count < $1.count }
        } else if Constants().userDefLangugaeKey == "en" {
            self.filteredData = filteredData.map { $0.nameEng.uppercased() }.sorted { $0.count < $1.count }
        } else {
            self.filteredData = filteredData.map { $0.nameCir.uppercased() }.sorted { $0.count < $1.count }
        }

        searchTableBiew.isHidden = filteredData.isEmpty
        searchTableBiew.reloadData()
    }

    func normalizeText(_ text: String) -> String {
        let punctuation = CharacterSet.punctuationCharacters
        return text.lowercased().components(separatedBy: punctuation).joined()
    }

    func searchBarShouldBeginEditing(_ searchBar: UISearchBar) -> Bool {
        if searchBar == searchEnd {
            didSelectSearchForStartingPoint = false
            tableViewTopConstraint.constant = CGFloat(60)
        } else {
            didSelectSearchForStartingPoint = true
            tableViewTopConstraint.constant = CGFloat(0)
        }

        searchTableBiew.isHidden = false
        return true
    }
}

extension TravelViewController: NavigationViewControllerDelegate {
    func coordinatesAreEqual(_ coord1: CLLocationCoordinate2D, _ coord2: CLLocationCoordinate2D, tolerance: Double) -> Bool {
        return abs(coord1.latitude - coord2.latitude) < tolerance &&
            abs(coord1.longitude - coord2.longitude) < tolerance
    }

    func navigationViewControllerDidDismiss(_ navigationViewController: MapboxNavigationUIKit.NavigationViewController, byCanceling canceled: Bool) {
        dismiss(animated: true)
        isNavStart = false

        waypointsArray.removeAll()
        coordinatesForPointsFromAdd.removeAll()
        wayPointsAditionalyAded.removeAll()
    }

    func navigationViewController(_ navigationViewController: NavigationViewController,
                                  didUpdate progress: RouteProgress,
                                  with location: CLLocation,
                                  rawLocation: CLLocation) {
        guard !waypointsWithNames.isEmpty else { return }

        let currentCoord = location.coordinate

        if waypointsWithNames.count == 2 {
            updateNavigationUI(with: waypointsWithNames[1], fallbackImage: "noimg")
            currentLocationWithName = waypointsWithNames[1]
            return
        }

        for (index, waypoint) in waypointsWithNames.enumerated() {
            let targetCoord = CLLocationCoordinate2D(
                latitude: waypoint.waypoint.lat,
                longitude: waypoint.waypoint.lon
            )

            guard coordinatesAreEqual(currentCoord, targetCoord, tolerance: Constants().tolerance) else {
                continue
            }

            print("Arrived at waypoint: \(waypoint.name)")

            if index + 1 < waypointsWithNames.count {
                let nextWaypoint = waypointsWithNames[index + 1]
                updateNavigationUI(with: nextWaypoint, fallbackImage: "mts_holder")
            }

            break
        }
    }

    private func updateNavigationUI(with waypoint: WaypointWithName, fallbackImage: String) {
        let localizedText = LocalizationManager.shared.localizeString(localizableString: "nextDestionationText")
        DispatchQueue.main.async {
            self.label.text = "\(localizedText)\n\(waypoint.name)"
        }

        guard let imageUrl = waypoint.image, !imageUrl.isEmpty else {
            DispatchQueue.main.async {
                self.imageView.image = UIImage(named: fallbackImage)
            }
            return
        }

        Task {
            NetworkService.shared.downloadImage(from: imageUrl) { image, error in
                DispatchQueue.main.async {
                    if let error = error {
                        print("Image download error: \(error.localizedDescription)")
                        self.imageView.image = UIImage(named: fallbackImage)
                    } else if let image = image {
                        self.imageView.image = image
                        self.currentLocationWithName = waypoint
                    }
                }
            }
        }
    }
}
