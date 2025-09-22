//
//  CameraViewModel.swift
//  Keeper
//
//  Created by Ignacio Arias on 23/05/2025.
//

import AVFoundation
import ReplayKit
import Contacts
import Photos
import HealthKit

final class CameraViewModel {
    var singleVideoSession = AVCaptureSession()
    var dualVideoSession = AVCaptureMultiCamSession()
    var audioDeviceInput: AVCaptureDeviceInput?
    var backDeviceInput: AVCaptureDeviceInput?
    var backVideoDataOutput = AVCaptureVideoDataOutput()
    var backViewLayer: AVCaptureVideoPreviewLayer?
    var backAudioDataOutput = AVCaptureAudioDataOutput()
    var frontDeviceInput: AVCaptureDeviceInput?
    var frontVideoDataOutput = AVCaptureVideoDataOutput()
    var frontViewLayer: AVCaptureVideoPreviewLayer?
    var frontAudioDataOutput = AVCaptureAudioDataOutput()

    let singleVideoSessionQueue = DispatchQueue(label: "single video session queue")

    let dualVideoSessionQueue = DispatchQueue(label: "dual video session queue")

    let dualVideoSessionOutputQueue = DispatchQueue(label: "dual video session data output queue")

    var isRecording = false
    var isRecordingSingleVideo = false
    var cameraWasActived = false

    var assetWriter: AssetWriter?

    let healthStore = HKHealthStore()
    let heartRateType = HKObjectType.quantityType(forIdentifier: .heartRate)!

    func setUpAudio(on: AVCaptureAudioDataOutputSampleBufferDelegate) -> Bool {
         //start configuring dual video session
        dualVideoSession.beginConfiguration()
        defer {
            //save configuration setting
            dualVideoSession.commitConfiguration()
        }

        // serach audio device for dual video session
        guard let audioDevice = AVCaptureDevice.default(for: .audio) else {
            print("no the microphone")
            return false
        }

        // append auido to dual video session
        do {
            audioDeviceInput = try AVCaptureDeviceInput(device: audioDevice)

            guard let audioInput = audioDeviceInput,
                dualVideoSession.canAddInput(audioInput) else {
                    print("no audio input")
                    return false
            }
            dualVideoSession.addInputWithNoConnections(audioInput)
        } catch {
            print("no audio input: \(error)")
            return false
        }

        //search audio port back
        guard let audioInputPort = audioDeviceInput,
            let backAudioPort = audioInputPort.ports(for: .audio, sourceDeviceType: audioDevice.deviceType, sourceDevicePosition: .back).first else {
            print("no front back port")
            return false
        }

        // search audio port front
        guard let frontAudioPort = audioInputPort.ports(for: .audio, sourceDeviceType: audioDevice.deviceType, sourceDevicePosition: .front).first else {
            print("no front audio port")
            return false
        }

        // append back output to dual video session
        guard dualVideoSession.canAddOutput(backAudioDataOutput) else {
            print("no back audio data output")
            return false
        }
        dualVideoSession.addOutputWithNoConnections(backAudioDataOutput)
        backAudioDataOutput.setSampleBufferDelegate(on, queue: dualVideoSessionOutputQueue)

        // append front ouput to dual video session
        guard dualVideoSession.canAddOutput(frontAudioDataOutput) else {
            print("no front audio data output")
            return false
        }
        dualVideoSession.addOutputWithNoConnections(frontAudioDataOutput)
        frontAudioDataOutput.setSampleBufferDelegate(on, queue: dualVideoSessionOutputQueue)

        // add back output to dual video session
        let backOutputConnection = AVCaptureConnection(inputPorts: [backAudioPort], output: backAudioDataOutput)
        guard dualVideoSession.canAddConnection(backOutputConnection) else {
            print("no back audio connection")
            return false
        }
        dualVideoSession.addConnection(backOutputConnection)

        // add front output to dual video session
        let frontutputConnection = AVCaptureConnection(inputPorts: [frontAudioPort], output: frontAudioDataOutput)
        guard dualVideoSession.canAddConnection(frontutputConnection) else {
            print("no front audio connection")
            return false
        }
        dualVideoSession.addConnection(frontutputConnection)

        return true
    }

    func setUpBackCamera(on: AVCaptureVideoDataOutputSampleBufferDelegate) -> Bool {
        //start configuring dual video session
        dualVideoSession.beginConfiguration()
            defer {
                //save configuration setting
                dualVideoSession.commitConfiguration()
            }

            //search back camera
            guard let backCamera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
                print("no back camera")
                return false
            }

            // append back camera input to dual video session
            do {
                backDeviceInput = try AVCaptureDeviceInput(device: backCamera)

                guard let backInput = backDeviceInput, dualVideoSession.canAddInput(backInput) else {
                    print("no back camera device input")
                    return false
                }
                dualVideoSession.addInputWithNoConnections(backInput)
            } catch {
                print("no back camera device input: \(error)")
                return false
            }

            // seach back video port
            guard let backDeviceInput = backDeviceInput,
                let backVideoPort = backDeviceInput.ports(for: .video, sourceDeviceType: backCamera.deviceType, sourceDevicePosition: backCamera.position).first else {
                print("no back camera input's video port")
                return false
            }

            // append back video ouput
            guard dualVideoSession.canAddOutput(backVideoDataOutput) else {
                print("no back camera output")
                return false
            }
            dualVideoSession.addOutputWithNoConnections(backVideoDataOutput)
            backVideoDataOutput.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: Int(kCVPixelFormatType_32BGRA)]
            backVideoDataOutput.setSampleBufferDelegate(on, queue: dualVideoSessionOutputQueue)

            // connect back ouput to dual video connection
            let backOutputConnection = AVCaptureConnection(inputPorts: [backVideoPort], output: backVideoDataOutput)
            guard dualVideoSession.canAddConnection(backOutputConnection) else {
                print("no connection to the back camera video data output")
                return false
            }
            dualVideoSession.addConnection(backOutputConnection)
            backOutputConnection.videoOrientation = .portrait

            // connect back input to back layer
            guard let backLayer = backViewLayer else {
                return false
            }
            let backConnection = AVCaptureConnection(inputPort: backVideoPort, videoPreviewLayer: backLayer)
            guard dualVideoSession.canAddConnection(backConnection) else {
                print("no a connection to the back camera video preview layer")
                return false
            }
            dualVideoSession.addConnection(backConnection)

        return true
    }

    func setUpFrontCamera(on: AVCaptureVideoDataOutputSampleBufferDelegate) -> Bool {
        //start configuring dual video session
        dualVideoSession.beginConfiguration()
        defer {
            //save configuration setting
            dualVideoSession.commitConfiguration()
        }

        //search front camera for dual video session
        guard let frontCamera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front) else {
            print("no front camera")
            return false
        }

        // append front camera input to dual video session
        do {
            frontDeviceInput = try AVCaptureDeviceInput(device: frontCamera)

            guard let frontInput = frontDeviceInput, dualVideoSession.canAddInput(frontInput) else {
                print("no front camera input")
                return false
            }
            dualVideoSession.addInputWithNoConnections(frontInput)
        } catch {
            print("no front input: \(error)")
            return false
        }

        // search front video port for dual video session
        guard let frontDeviceInput = frontDeviceInput,
              let frontVideoPort = frontDeviceInput.ports(for: .video, sourceDeviceType: frontCamera.deviceType, sourceDevicePosition: frontCamera.position).first else {
            print("no front camera device input's video port")
            return false
        }

        // append front video output to dual video session
        guard dualVideoSession.canAddOutput(frontVideoDataOutput) else {
            print("no the front camera video output")
            return false
        }
        dualVideoSession.addOutputWithNoConnections(frontVideoDataOutput)
        frontVideoDataOutput.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: Int(kCVPixelFormatType_32BGRA)]
        frontVideoDataOutput.setSampleBufferDelegate(on, queue: dualVideoSessionOutputQueue)

        // connect front output to dual video session
        let frontOutputConnection = AVCaptureConnection(inputPorts: [frontVideoPort], output: frontVideoDataOutput)
        guard dualVideoSession.canAddConnection(frontOutputConnection) else {
            print("no connection to the front video output")
            return false
        }
        dualVideoSession.addConnection(frontOutputConnection)
        frontOutputConnection.videoOrientation = .portrait
        frontOutputConnection.automaticallyAdjustsVideoMirroring = false
        frontOutputConnection.isVideoMirrored = true

        // connect front input to front layer
        guard let frontLayer = frontViewLayer else {
            return false
        }
        let frontLayerConnection = AVCaptureConnection(inputPort: frontVideoPort, videoPreviewLayer: frontLayer)
        guard dualVideoSession.canAddConnection(frontLayerConnection) else {
            print("no connection to front layer")
            return false
        }
        dualVideoSession.addConnection(frontLayerConnection)
        frontLayerConnection.automaticallyAdjustsVideoMirroring = false
        frontLayerConnection.isVideoMirrored = true

        return true
    }

    func setUpSingleCamera(on: AVCaptureVideoDataOutputSampleBufferDelegate) -> Bool {
        singleVideoSession.beginConfiguration()
        defer {
            singleVideoSession.commitConfiguration()
        }

        guard let frontCamera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
            print("no back camera")
            return false
        }

        do {
            frontDeviceInput = try AVCaptureDeviceInput(device: frontCamera)

            guard let frontInput = frontDeviceInput, singleVideoSession.canAddInput(frontInput) else {
                print("no front camera input")
                return false
            }
            singleVideoSession.addInputWithNoConnections(frontInput)
        } catch {
            print("no front input: \(error)")
            return false
        }

        // search front video port for dual video session
        guard let frontDeviceInput = frontDeviceInput,
              let frontVideoPort = frontDeviceInput.ports(for: .video, sourceDeviceType: frontCamera.deviceType, sourceDevicePosition: frontCamera.position).first else {
            print("no front camera device input's video port")
            return false
        }

        // append front video output to dual video session
        guard singleVideoSession.canAddOutput(frontVideoDataOutput) else {
            print("no the front camera video output")
            return false
        }
        singleVideoSession.addOutputWithNoConnections(frontVideoDataOutput)
        frontVideoDataOutput.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: Int(kCVPixelFormatType_32BGRA)]
        frontVideoDataOutput.setSampleBufferDelegate(on, queue: dualVideoSessionOutputQueue)

        // connect front output to dual video session
        let frontOutputConnection = AVCaptureConnection(inputPorts: [frontVideoPort], output: frontVideoDataOutput)
        guard singleVideoSession.canAddConnection(frontOutputConnection) else {
            print("no connection to the front video output")
            return false
        }
        singleVideoSession.addConnection(frontOutputConnection)
        frontOutputConnection.videoOrientation = .portrait
        frontOutputConnection.automaticallyAdjustsVideoMirroring = false
        frontOutputConnection.isVideoMirrored = false

        // connect front input to front layer
        guard let frontLayer = frontViewLayer else {
            return false
        }
        let frontLayerConnection = AVCaptureConnection(inputPort: frontVideoPort, videoPreviewLayer: frontLayer)
        guard singleVideoSession.canAddConnection(frontLayerConnection) else {
            print("no connection to single layer")
            return false
        }
        singleVideoSession.addConnection(frontLayerConnection)
        frontLayerConnection.automaticallyAdjustsVideoMirroring = false
        frontLayerConnection.isVideoMirrored = false

        return true
    }

    func cameraPermission() -> Bool {
        AVCaptureDevice.authorizationStatus(for: .video) == .authorized
    }
    func audioPermission() -> Bool {
        AVAudioSession.sharedInstance().recordPermission == .granted
    }
    func contactPermission() -> Bool {
        if #available(iOS 18.0, *) {
            return CNContactStore.authorizationStatus(for: .contacts) == .authorized || CNContactStore.authorizationStatus(for: .contacts) == .limited
        } else {
            return CNContactStore.authorizationStatus(for: .contacts) == .authorized
        }
    }
    func healthPermission() -> Bool {
        if HKHealthStore.isHealthDataAvailable() {
            let permissionType = HKQuantityType.quantityType(forIdentifier: .heartRate)!
            let status = self.healthStore.authorizationStatus(for: permissionType)
            return status == .sharingAuthorized
        } else { return false }
    }
    func libraryPermission() -> Bool {
        PHPhotoLibrary.authorizationStatus(for: .addOnly) == .authorized
    }

    func checkPermissions() -> Bool {
        return cameraPermission() && audioPermission() && contactPermission() && healthPermission() && libraryPermission()
    }

    func searchAuthorize() {
        checkCameraPermission()
    }

    func checkCameraPermission() {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .authorized:
            checkMicrophonePermission()
        case .notDetermined:
            requestCameraAccess()
        case .denied, .restricted:
            break
        @unknown default:
            break
        }
    }

    private func requestCameraAccess() {
        AVCaptureDevice.requestAccess(for: .video) { granted in
            DispatchQueue.main.async {
                if granted {
                    self.checkMicrophonePermission()
                }
            }
        }
    }

    private func checkMicrophonePermission() {
        let status = AVAudioSession.sharedInstance().recordPermission
        switch status {
        case .granted:
            checkHeartRatePermission()
        case .undetermined:
            requestMicrophonePermission()
        case .denied:
            break
        @unknown default:
            break
        }
    }

    private func requestMicrophonePermission() {
        AVAudioSession.sharedInstance().requestRecordPermission { granted in
            DispatchQueue.main.async {
                if granted {
                    self.checkHeartRatePermission()
                }
            }
        }
    }

    private func checkHeartRatePermission() {
        guard HKHealthStore.isHealthDataAvailable() else {
            return
        }

        let status = healthStore.authorizationStatus(for: heartRateType)

        switch status {
        case .sharingAuthorized:
            checkContactPermission()
        case .notDetermined:
            requestHeartRatePermission()
            requestAuthorization()
        case .sharingDenied:
            requestHeartRatePermission()
        @unknown default:
            break
        }
    }

    private func requestAuthorization() {
        let typesToRead: Set<HKObjectType> = [
            heartRateType
        ]

        healthStore.requestAuthorization(toShare: [heartRateType], read: typesToRead) { [weak self] success, error in
            guard let self else { return }
            DispatchQueue.main.async {
                if success {
                    let status = self.healthStore.authorizationStatus(for: self.heartRateType)
                    print("Nuevo estado: \(status.rawValue)")
                }
            }
        }
    }

    private func requestHeartRatePermission() {
        guard HKHealthStore.isHealthDataAvailable() else {
            return
        }

        healthStore.requestAuthorization(toShare: [heartRateType], read: [heartRateType]) { [weak self] success, error in
            DispatchQueue.main.async {
                if success {
                    self?.permissionsUpdated = true
                    self?.checkContactPermission()
                }
            }
        }
    }

    private func checkContactPermission() {
        let contactStatus = CNContactStore.authorizationStatus(for: .contacts)

        switch contactStatus {
        case .notDetermined:
            requestContactPermission()
        case .authorized, .limited:
            checkStoragePermission()
        default:
            break
        }
    }

    private func requestContactPermission() {
        CNContactStore().requestAccess(for: .contacts) { granted, error in
            DispatchQueue.main.async {
                if granted {
                    self.permissionsUpdated = true
                    self.checkStoragePermission()
                }
            }
        }
    }

    private func checkStoragePermission() {
        if PHPhotoLibrary.authorizationStatus(for: .addOnly) == .authorized {
            permissionsUpdated = true
        } else if PHPhotoLibrary.authorizationStatus(for: .addOnly) == .notDetermined {
            PHPhotoLibrary.requestAuthorization { status in
                guard status == .authorized || status == .limited else {
                    print("🚫 Sin permisos para acceder a la galería")
                    self.permissionsUpdated = false
                    return
                }
                self.permissionsUpdated = true
                print("✅ Permiso para guardar en galería")
            }
        }
    }

    @Published var permissionsUpdated: Bool?

    func startSimulation() {
        let healthStore = HKHealthStore()
        let heartRateType = HKQuantityType.quantityType(forIdentifier: .heartRate)!

        // Solicitar permiso
        healthStore.requestAuthorization(toShare: [heartRateType], read: [heartRateType]) { (success, error) in
            if success {
                print("Permiso concedido para acceder a los datos de frecuencia cardiaca")

                // Crear un simulador de frecuencia cardiaca
                let heartRateQuantity = HKQuantity(unit: HKUnit(from: "count/min"), doubleValue: 72.0) // Ritmo cardíaco inicial
                let heartRateSample = HKQuantitySample(type: heartRateType, quantity: heartRateQuantity, start: Date(), end: Date())

                // Guardar datos
                healthStore.save(heartRateSample) { (success, error) in
                    if success {
                        print("Datos de frecuencia cardiaca simulados guardados")
                    } else {
                        print("Error al guardar datos: \(error?.localizedDescription ?? "Desconocido")")
                    }
                }

            } else {
                print("Permiso denegado para acceder a los datos de frecuencia cardiaca")
            }
        }
    }

    @Published var hearthRate: Double = 0
    private let unit = HKUnit(from: "count/min")
    var eventActive: Bool = false

    // nota: la app de healkit esta en los iphones y se actualizan con el reloj de forma independiente. Los datos actualizados en esa app los consulto con esta request y de ahi saco el ritmo cardiaco
    func requestForHealRate() {
        guard let sampleType = HKObjectType.quantityType(forIdentifier: .heartRate) else { return }
        let startDate = Calendar.current.date(byAdding: .month, value: -1, to: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: Date(), options: .strictEndDate)
        let sortDescription = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        let query = HKSampleQuery(sampleType: sampleType, predicate: predicate, limit: Int(HKObjectQueryNoLimit), sortDescriptors: [sortDescription]) { [weak self] sample, results, error in
            guard error == nil else { return }

            if let result = results?[0], let data = result as? HKQuantitySample, let unit = self?.unit {
                let latestHR = data.quantity.doubleValue(for: unit)
//                print("Latest Hr: \(latestHR) BMP")
                if latestHR > 140 {
                    self?.eventActive = true
//                    self?.setValueInHealthKit()
                    self?.hearthRate = latestHR
                }
            }
        }

        healthStore.execute(query)
    }

    func setValueInHealthKit() {
        let heartRateQuantity = HKQuantity(unit: unit, doubleValue: 72.0)
        let heartRateSample = HKQuantitySample(type: heartRateType, quantity: heartRateQuantity, start: Date(), end: Date())

        healthStore.save(heartRateSample) { (success, error) in
            if success {
                print("Datos de frecuencia cardiaca simulados guardados")
            } else {
                print("Error al guardar datos: \(error?.localizedDescription ?? "Desconocido")")
            }
        }
    }

    func setTestValueInHealthKit() {
        let heartRateQuantity = HKQuantity(unit: unit, doubleValue: 160.0)
        let heartRateSample = HKQuantitySample(type: heartRateType, quantity: heartRateQuantity, start: Date(), end: Date())

        healthStore.save(heartRateSample) { (success, error) in
            if success {
                print("Datos de frecuencia cardiaca simulados guardados")
            } else {
                print("Error al guardar datos: \(error?.localizedDescription ?? "Desconocido")")
            }
        }
    }

    func updateLocation() {
    }
}
