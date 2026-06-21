//
//  GpsStatusChecker.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 22.8.24..
//

import CoreLocation

protocol GpsStatusListener: AnyObject {
    func onGpsEnabled()
    func onGpsDisabled()
}

class GpsStatusChecker: NSObject, CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()
    private(set) var currentLocation: CLLocation?

    weak var listener: GpsStatusListener?
    var onLocation: ((CLLocation) -> Void)?

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyNearestTenMeters
        locationManager.requestWhenInUseAuthorization()
    }

    func checkGpsStatus() -> Bool {
        return CLLocationManager.locationServicesEnabled() &&
            CLLocationManager.authorizationStatus() != .denied
    }
    
    func startMonitoring() {
        if CLLocationManager.locationServicesEnabled() {
            locationManager.startUpdatingLocation()
        } else {
            listener?.onGpsDisabled()
        }
    }
    
    func stopMonitoring() {
        locationManager.stopUpdatingLocation()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.last else { return }
        currentLocation = loc
        onLocation?(loc)
    }

    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        switch status {
        case .authorizedWhenInUse, .authorizedAlways:
            listener?.onGpsEnabled()
            locationManager.startUpdatingLocation()
        case .denied, .restricted:
            listener?.onGpsDisabled()
        default:
            break
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        if let clError = error as? CLError {
            switch clError.code {
            case .locationUnknown:
                return
            case .denied:
                listener?.onGpsDisabled()
                locationManager.stopUpdatingLocation()
            default:
                print("Location manager error: \(clError.code.rawValue) - \(clError.localizedDescription)")
            }
        } else {
            print("Location manager error: \(error.localizedDescription)")
        }
    }
}
