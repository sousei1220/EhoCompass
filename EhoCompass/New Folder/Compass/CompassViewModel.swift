//
//  CompassViewModel.swift
//  EhoCompass
//
//  Created by 大塚創生 on 2026/01/11.
//

import Foundation
import CoreLocation
import Combine

@MainActor
final class CompassViewModel: NSObject, ObservableObject {
    @Published var heading: CLLocationDirection = 0
    @Published var isAvailable: Bool = false
    @Published var errorMessage: String?

    private let locationManager = CLLocationManager()

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.headingFilter = kCLHeadingFilterNone
        locationManager.headingOrientation = .portrait
        refreshAvailability()
    }

    func requestAuthorizationIfNeeded() {
        let status = CLLocationManager.authorizationStatus()
        switch status {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        default:
            break
        }
    }

    func start() {
        requestAuthorizationIfNeeded()
        guard CLLocationManager.headingAvailable() else {
            isAvailable = false
            errorMessage = "このデバイスではコンパスが利用できません"
            return
        }
        isAvailable = true
        errorMessage = nil
        locationManager.startUpdatingHeading()
    }

    func stop() {
        locationManager.stopUpdatingHeading()
    }

    private func refreshAvailability() {
        // 位置情報の許可ダイアログを、未決定の場合のみ表示
        switch CLLocationManager.authorizationStatus() {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        default:
            break
        }
        // デバイスがヘディング取得に対応しているかどうかを反映
        isAvailable = CLLocationManager.headingAvailable()
    }
}

extension CompassViewModel: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        let value = newHeading.trueHeading > 0 ? newHeading.trueHeading : newHeading.magneticHeading
        heading = fmod(value + 360, 360)
    }

    func locationManagerShouldDisplayHeadingCalibration(_ manager: CLLocationManager) -> Bool {
        true
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .denied, .restricted:
            errorMessage = "位置情報の権限がありません"
            stop()
        default:
            errorMessage = nil
        }
        refreshAvailability()
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        errorMessage = (error as NSError).localizedDescription
    }
}
