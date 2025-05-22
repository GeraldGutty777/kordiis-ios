//
//  PermissionsHelper.swift
//  Keeper
//
//  Created by Matias Castillo on 28/02/2025.
//

import Foundation
import UIKit
import AVFoundation
import HealthKit
import Contacts

final class PermissionsHelper {
    
    static let shared = PermissionsHelper()
    private let healthStore = HKHealthStore()
    
    private var cameraPermission = false
    private var microphonePermission = false
    private var healthKitPermission = false
    private var contactsPermission = false
    
    func checkAllPermissions() -> Bool {
        return (cameraPermission && microphonePermission && healthKitPermission && contactsPermission)
    }

    func checkCameraAndMicroPhonePermissions() -> Bool {
        checkCameraPermission()
        checkMicrophonePermission()
        
        return (cameraPermission && microphonePermission)
    }
    
    func checkHealthKitPermission() -> Bool {
        checkHeartRatePermission()
        
        return healthKitPermission
    }
    
    func checkContactPermission() -> Bool {
        checkAndRequestContactPermission()
        
        return contactsPermission
    }
    
    private func checkCameraPermission() {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .authorized:
            cameraPermission = true
        case .notDetermined:
            cameraPermission = false
        case .denied, .restricted:
            cameraPermission = false
        @unknown default:
            break
        }
    }
    
    private func checkMicrophonePermission() {
        let status = AVAudioSession.sharedInstance().recordPermission
        switch status {
        case .granted:
            microphonePermission = true
        case .undetermined:
            microphonePermission = false
        case .denied:
            microphonePermission = false
        @unknown default:
            break
        }
    }
    
    private func checkHeartRatePermission() {
        guard HKHealthStore.isHealthDataAvailable() else {
            return
        }
        
        let heartRateType = HKObjectType.quantityType(forIdentifier: .heartRate)!
        let status = healthStore.authorizationStatus(for: heartRateType)
        
        switch status {
        case .sharingAuthorized:
            healthKitPermission = true
        case .notDetermined:
            healthKitPermission = false
        case .sharingDenied:
            healthKitPermission = false
        @unknown default:
            break
        }
    }
    
    func checkAndRequestContactPermission() {
        let status = CNContactStore.authorizationStatus(for: .contacts)
        
        switch status {
        case .authorized:
            contactsPermission = true
        case .denied, .restricted:
            contactsPermission = false
        case .notDetermined:
            contactsPermission = false
        default:
            contactsPermission = false
        }
    }

}
