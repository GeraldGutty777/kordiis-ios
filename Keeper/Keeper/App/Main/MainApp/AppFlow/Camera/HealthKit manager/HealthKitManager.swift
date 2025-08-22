//
//  HealthKitManager.swift
//  Kordiis
//
//  Created by Ignacio Arias on 14/07/2025.
//

import Foundation
import HealthKit

extension Notification.Name {
    static var didReceiveNewHealthInformation: Notification.Name = .init("didReceiveNewHealthInformation")
    static var showActiveEvent: Notification.Name = .init("ACTIVE_SHOW_EVENT")
    static var cancelAll: Notification.Name = .init("CANCEL_ALL")
    static var buttonCameraPress: Notification.Name = Notification.Name("BUTTON_CAMERA_PRESS")
    static var buttonCameraFinish: Notification.Name = Notification.Name("BUTTON_CAMERA_FINISH")
    static var buttonCameraLongPress: Notification.Name = Notification.Name("BUTTON_CAMERA_LONG_PRESS")
//    static var notificationPress: Notification.Name = Notification.Name("NOTIFICATION_PRESS")
}

extension NSNotification.Name {
    static var notificationPress = NSNotification.Name("NOTIFICATION_PRESS")
}

final class PhoneHealthManager {

    static var shared = PhoneHealthManager()
    private static var timer = Timer()

    private var healthStore = HKHealthStore()
    private var query: HKAnchoredObjectQuery?
    private var queryAnchor: HKQueryAnchor?
    private var quantityTypeIdentifier: HKQuantityTypeIdentifier!
    private var running: Bool = false
    let heartRateQuantity = HKUnit(from: "count/min")

    enum HealthkitSetupError: Error {
        case notAvailableOnDevice
        case dataTypeNotAvailable
        case healthKitNotAvailable
    }

    enum AuthOption {
        case heartRate
    }

    func authorizeHealthKit(completion: ((Result<Bool, Error>) -> Void)?) {
        guard HKHealthStore.isHealthDataAvailable() else {
            completion?(.failure(HealthkitSetupError.healthKitNotAvailable))
            return
        }
        guard let heartRate = HKObjectType.quantityType(forIdentifier: .heartRate) else {
            completion?(.failure(HealthkitSetupError.dataTypeNotAvailable))
            return
        }
        let healthKitTypesToWrite: Set<HKSampleType> = [HKObjectType.workoutType(), heartRate]

        let healthKitTypesToRead: Set<HKObjectType> = [heartRate,
                                                       HKObjectType.workoutType()]

        healthStore.requestAuthorization(toShare: healthKitTypesToWrite,
                                         read: healthKitTypesToRead) { (success, error) in
            if error != nil {
                completion?(.failure(HealthkitSetupError.dataTypeNotAvailable))
            } else {
                completion?(.success(success))
            }
        }
    }

    func getAuthorization(for option: AuthOption) -> HKAuthorizationStatus? {
        switch option {
        case .heartRate:
            guard let heartRateType = HKObjectType.quantityType(forIdentifier: .heartRate) else {
                return nil
            }
            return healthStore.authorizationStatus(for: heartRateType)
        }
    }

    func updateHandler(query: HKAnchoredObjectQuery, newSamples: [HKSample]?, deleteSamples: [HKDeletedObject]?, newAnchor: HKQueryAnchor?, error: Error?) {
        guard running else { return }

        if let error = error {
            print("Health query error \(error)")
        } else {
            if let newSamples = newSamples as? [HKQuantitySample], !newSamples.isEmpty {
                print("Received \(newSamples.count) new samples")
                DispatchQueue.main.async {
                    self.process(newSamples.sorted(by: { $0.startDate > $1.startDate }))
                }
            }

            self.queryAnchor = newAnchor
//            self.runAnchoredQuery()
        }
    }

    func starQuerying(quantityTypeIdentifier: HKQuantityTypeIdentifier) {
        self.quantityTypeIdentifier = quantityTypeIdentifier

        self.running = true
        self.queryAnchor = nil
        self.query = nil

        self.runAnchoredQuery()
    }

    func runAnchoredQuery() {
        guard let sampleType = HKObjectType.quantityType(forIdentifier: quantityTypeIdentifier) else {
            return
        }

        let startDate = Calendar.current.date(byAdding: .day, value: -1, to: Date())

        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: .distantFuture, options: .strictEndDate)

        self.query = HKAnchoredObjectQuery(type: sampleType, predicate: predicate, anchor: queryAnchor, limit: HKObjectQueryNoLimit, resultsHandler: self.updateHandler)

        self.query!.updateHandler = self.updateHandler

        healthStore.execute(self.query!)
    }

    private func process(_ samples: [HKQuantitySample]) {
        if !samples.isEmpty,
           let lastDate = samples.last?.endDate,
           let lastHeartRate = samples.last?.quantity.doubleValue(for: heartRateQuantity) {
            let healthInformation = HealthInformation(date: lastDate, heartRate: lastHeartRate)
            NotificationCenter.default.post(name: .didReceiveNewHealthInformation, object: healthInformation)
        }
    }

    func stopAnchoredQuery() {
        running = false
        guard query != nil else { return }
        
        healthStore.stop(query!)
        
        print("Health anchored query stopped")
        self.query = nil
        self.queryAnchor = nil
    }
}
