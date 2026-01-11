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
            errorMessage = "お使いのデバイスでは方位情報が利用できません"
            return
        }
        // 認可状態に応じた案内（locationManagerDidChangeAuthorization と同等のロジック）
        switch CLLocationManager.authorizationStatus() {
        case .denied, .restricted:
            errorMessage = "位置情報の許可をしていただくと方位の精度が向上します"
        default:
            errorMessage = nil
        }
        
        isAvailable = true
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

    private func normalizeHeading(_ value: CLLocationDirection) -> CLLocationDirection {
        var h = value.truncatingRemainder(dividingBy: 360)
        if h < 0 {
            h += 360
        }
        if abs(h - 360) < 0.0001 || h >= 359.9999 {
            h = 0
        }
        let rounded = (h * 10).rounded() / 10
        return rounded
    }
}

extension CompassViewModel: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        let base = newHeading.trueHeading > 0 ? newHeading.trueHeading : newHeading.magneticHeading
        heading = normalizeHeading(base)
    }

    func locationManagerShouldDisplayHeadingCalibration(_ manager: CLLocationManager) -> Bool {
        true
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .denied, .restricted:
            errorMessage = "位置情報の許可をしていただくと方位の精度が向上します"
        default:
            errorMessage = nil
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        errorMessage = (error as NSError).localizedDescription
    }
}
