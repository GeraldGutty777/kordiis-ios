//
//  LocationManager.swift
//  Kordiis
//
//  Created by Ignacio Arias on 19/08/2025.
//

import Foundation
import Combine
import CoreLocation

class LocationManager: NSObject {

    @Published var location: CLLocationCoordinate2D?

    private let locationManager = CLLocationManager()

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.startUpdatingLocation()
        requestPermission()
    }

    func requestPermission() {
        if locationManager.authorizationStatus != .authorizedAlways {
            locationManager.requestAlwaysAuthorization()
        }
    }
}

extension LocationManager: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        location = locations.first?.coordinate
        locationManager.stopUpdatingLocation()
    }
}
