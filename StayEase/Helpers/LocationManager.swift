//
//  LocationManager.swift
//  StayEase
//
//  Created by Abdullah Almuhairi on 05/12/2026.
//

import Foundation
import CoreLocation
import Combine
import SwiftData

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {

    private let manager = CLLocationManager()

    @Published var userLocation: CLLocation?
    @Published var permissionText = "Not asked yet"

    override init() {
        super.init()
        manager.delegate = self
    }

    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        switch status {
        case .notDetermined:
            print("Location permission: not determined.")
            permissionText = "Not asked yet"
        case .restricted, .denied:
            print("Location permission: denied/restricted.")
            permissionText = "Denied (change it in Settings)"
        case .authorizedWhenInUse, .authorizedAlways:
            print("Location permission: granted.")
            permissionText = "Allowed"
            manager.startUpdatingLocation()
        @unknown default:
            print("Unknown authorization status.")
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        userLocation = locations.last
    }

    func distanceText(hotel: Hotel) -> String {
        if let userLocation = userLocation {
            let hotelLocation = CLLocation(latitude: hotel.latitude, longitude: hotel.longitude)
            let meters = userLocation.distance(from: hotelLocation)
            return String(format: "%.1f km from you", meters / 1000)
        }
        return ""
    }
}
