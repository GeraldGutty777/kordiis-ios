//
//  Test 2.swift
//  Keeper
//
//  Created by Ignacio Arias on 03/06/2025.
//

import AVFoundation
import ReplayKit

class CameraBufferManager: NSObject {
    let captureSession = AVCaptureSession()
    private var videoOutput: AVCaptureVideoDataOutput!
    private var assetWriter: AVAssetWriter?
    private var videoWriterInput: AVAssetWriterInput?
    private var currentVideoFile: URL?
    private var lastClipStartTime: Date?
    private var bufferQueue = DispatchQueue(label: "video.buffer.queue")
    private var clipDuration: TimeInterval // 60 seconds buffer
    private var tempClipURLs: [URL] = []

    let dualVideoSession = AVCaptureMultiCamSession()

    private var backDeviceInput: AVCaptureDeviceInput?
    private var backVideoDataOutput = AVCaptureVideoDataOutput()
    private var backVideoWriterInput: AVAssetWriterInput?
    var backViewLayer: AVCaptureVideoPreviewLayer?
    private var frontDeviceInput: AVCaptureDeviceInput?
    private var frontVideoDataOutput = AVCaptureVideoDataOutput()
    private var frontVideoWriterInput: AVAssetWriterInput?
    var frontViewLayer: AVCaptureVideoPreviewLayer?
    // Escritores de video para cada cámara
    private var backAssetWriter: AVAssetWriter?
    private var frontAssetWriter: AVAssetWriter?
    // Duración del búfer (30 segundos)
    private let bufferDuration: TimeInterval = 10.0
    private var backLastClipStartTime: Date?
    private var frontLastClipStartTime: Date?
    // Archivos temporales para cada flujo
    private var backTempFiles = [URL]()
    private var frontTempFiles = [URL]()
    private var backTempClipURLs: [URL] = []
    private var frontTempClipURLs: [URL] = []

    private var constantCameraActive: Bool = false

    init(duration: TimeInterval) {
        clipDuration = duration
        super.init()
    }

    func setupCamera() {
        captureSession.sessionPreset = .medium

        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let cameraInput = try? AVCaptureDeviceInput(device: camera) else {
            fatalError("Could not set up camera input")
        }

        if captureSession.canAddInput(cameraInput) {
            captureSession.addInput(cameraInput)
        }

        videoOutput = AVCaptureVideoDataOutput()
        videoOutput.setSampleBufferDelegate(self, queue: bufferQueue)

        if captureSession.canAddOutput(videoOutput) {
            captureSession.addOutput(videoOutput)
        }

    }

    func setupDualCamera() {
        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let cameraInput = try? AVCaptureDeviceInput(device: camera) else {
            fatalError("Could not set up camera input")
        }

        if dualVideoSession.canAddInput(cameraInput) {
            dualVideoSession.addInput(cameraInput)
        }

        backVideoDataOutput = AVCaptureVideoDataOutput()
        backVideoDataOutput.setSampleBufferDelegate(self, queue: bufferQueue)

        if dualVideoSession.canAddOutput(backVideoDataOutput) {
            dualVideoSession.addOutput(backVideoDataOutput)
        }

        guard let camera2 = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front),
              let cameraInputFront = try? AVCaptureDeviceInput(device: camera2) else {
            fatalError("Could not set up camera input")
        }

        if dualVideoSession.canAddInput(cameraInputFront) {
            dualVideoSession.addInput(cameraInputFront)
        }

        frontVideoDataOutput = AVCaptureVideoDataOutput()
        frontVideoDataOutput.setSampleBufferDelegate(self, queue: bufferQueue)
        
        if dualVideoSession.canAddOutput(frontVideoDataOutput) {
            dualVideoSession.addOutput(frontVideoDataOutput)
        }
    }

    func setUpBackCamera() -> Bool {
        dualVideoSession.beginConfiguration()
        defer {
            dualVideoSession.commitConfiguration()
        }

        //search back camera
        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
            fatalError("Could not set up camera input")
        }

        // append back camera input to dual video session
        do {
            backDeviceInput = try AVCaptureDeviceInput(device: camera)

            guard let backInput = backDeviceInput, dualVideoSession.canAddInput(backInput) else {
                print("no back camera device input")
                return false
            }
            dualVideoSession.addInputWithNoConnections(backInput)
        } catch {
            print("no back camera device input: \(error)")
            return false
        }

        guard let backDeviceInput = backDeviceInput,
              let backVideoPort = backDeviceInput.ports(for: .video, sourceDeviceType: camera.deviceType, sourceDevicePosition: camera.position).first else {
            print("no back camera device input's video port")
            return false
        }

        // append back video output to dual video session
        backVideoDataOutput = AVCaptureVideoDataOutput()
        guard dualVideoSession.canAddOutput(backVideoDataOutput) else {
            print("no the back camera video output")
            return false
        }
        dualVideoSession.addOutputWithNoConnections(backVideoDataOutput)
        backVideoDataOutput.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: Int(kCVPixelFormatType_32BGRA)]
        backVideoDataOutput.setSampleBufferDelegate(self, queue: bufferQueue)

        let backOutputConnection = AVCaptureConnection(inputPorts: [backVideoPort], output: backVideoDataOutput)
        guard dualVideoSession.canAddConnection(backOutputConnection) else {
            print("no connection to the back video output")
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

    func setUpFrontCamera() -> Bool {
        dualVideoSession.beginConfiguration()
        defer {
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

        // connect front output to dual video session
        guard let frontDeviceInput = frontDeviceInput,
              let frontVideoPort = frontDeviceInput.ports(for: .video, sourceDeviceType: frontCamera.deviceType, sourceDevicePosition: frontCamera.position).first else {
            print("no front camera device input's video port")
            return false
        }

        // append front video output to dual video session
        frontVideoDataOutput = AVCaptureVideoDataOutput()
        guard dualVideoSession.canAddOutput(frontVideoDataOutput) else {
            print("no the front camera video output")
            return false
        }
        dualVideoSession.addOutputWithNoConnections(frontVideoDataOutput)
        frontVideoDataOutput.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: Int(kCVPixelFormatType_32BGRA)]
        frontVideoDataOutput.setSampleBufferDelegate(self, queue: bufferQueue)

        let frontOutputConnection = AVCaptureConnection(inputPorts: [frontVideoPort], output: frontVideoDataOutput)
        guard dualVideoSession.canAddConnection(frontOutputConnection) else {
            print("no connection to the front video output")
            return false
        }
        dualVideoSession.addConnection(frontOutputConnection)
        frontOutputConnection.videoOrientation = .portrait
        frontOutputConnection.automaticallyAdjustsVideoMirroring = false
        frontOutputConnection.isVideoMirrored = true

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

        return true
    }
}

extension CameraBufferManager: AVCaptureVideoDataOutputSampleBufferDelegate {

    func captureOutput(_ output: AVCaptureOutput,
                      didOutput sampleBuffer: CMSampleBuffer,
                      from connection: AVCaptureConnection) {
        // Determinar qué cámara está enviando datos
        if output == backVideoDataOutput {
            processBackCameraBuffer(sampleBuffer)
        } else if output == frontVideoDataOutput {
            processFrontCameraBuffer(sampleBuffer)
        }
    }

    private func processBackCameraBuffer(_ sampleBuffer: CMSampleBuffer) {
        // Iniciar nuevo clip si es necesario
        if backAssetWriter == nil || Date().timeIntervalSince(backLastClipStartTime ?? Date()) > clipDuration {
            startNewClip(sampleBuffer: sampleBuffer, camera: .back)
        }

        // Escribir el buffer si está listo
        if let writer = backAssetWriter,
           writer.status == .writing,
           let input = backVideoWriterInput,
           input.isReadyForMoreMediaData {

            input.append(sampleBuffer)
        }
    }

    private func processFrontCameraBuffer(_ sampleBuffer: CMSampleBuffer) {
        // Iniciar nuevo clip si es necesario
        if frontAssetWriter == nil || Date().timeIntervalSince(frontLastClipStartTime ?? Date()) > clipDuration {
            startNewClip(sampleBuffer: sampleBuffer, camera: .front)
        }

        // Escribir el buffer si está listo
        if let writer = frontAssetWriter,
           writer.status == .writing,
           let input = frontVideoWriterInput,
           input.isReadyForMoreMediaData {

            input.append(sampleBuffer)
        }
    }

    private func startNewClip(sampleBuffer: CMSampleBuffer, camera: AVCaptureDevice.Position) {
        bufferQueue.async {
            // Finalizar escritura actual si existe
            self.finishCurrentClip(for: camera)

            // Crear nuevo archivo temporal
            let fileURL = self.newTempFileURL(camera: camera)

            // Configurar nuevo escritor de video
            do {
                let writer = try AVAssetWriter(url: fileURL, fileType: .mp4)

                // Configuración de video según la cámara
                let settings: [String: Any]
                if camera == .back {
                    settings = [AVVideoCodecKey: AVVideoCodecType.h264,
                               AVVideoWidthKey: 1920,
                               AVVideoHeightKey: 1080]
                    self.backAssetWriter = writer
                    self.backLastClipStartTime = Date()
                } else {
                    settings = [AVVideoCodecKey: AVVideoCodecType.h264,
                               AVVideoWidthKey: 1280,
                               AVVideoHeightKey: 720]
                    self.frontAssetWriter = writer
                    self.frontLastClipStartTime = Date()
                }

                let videoInput = AVAssetWriterInput(mediaType: .video, outputSettings: settings)
                videoInput.expectsMediaDataInRealTime = true

                if writer.canAdd(videoInput) {
                    writer.add(videoInput)

                    if camera == .back {
                        self.backVideoWriterInput = videoInput
                    } else {
                        self.frontVideoWriterInput = videoInput
                    }
                }

                writer.startWriting()
                writer.startSession(atSourceTime: CMSampleBufferGetPresentationTimeStamp(sampleBuffer))

                // Gestionar archivos temporales
                if camera == .back {
                    self.backTempClipURLs.append(fileURL)
                    self.cleanupOldClips(for: .back)
                } else {
                    self.frontTempClipURLs.append(fileURL)
                    self.cleanupOldClips(for: .front)
                }

            } catch {
                print("Error iniciando nuevo clip: \(error)")
            }
        }
    }

    private func finishCurrentClip(for camera: AVCaptureDevice.Position) {
        let writer: AVAssetWriter?
        let input: AVAssetWriterInput?

        if camera == .back {
            writer = backAssetWriter
            input = backVideoWriterInput
        } else {
            writer = frontAssetWriter
            input = frontVideoWriterInput
        }

        guard let currentWriter = writer, currentWriter.status == .writing else { return }

        input?.markAsFinished()
        currentWriter.finishWriting { [weak self] in
            if currentWriter.status == .completed {
                print("Clip finalizado correctamente para cámara: \(camera == .back ? "Trasera" : "Frontal")")
            } else {
                print("Error finalizando clip: \(currentWriter.error?.localizedDescription ?? "Desconocido")")
                try? FileManager.default.removeItem(at: currentWriter.outputURL)
            }

            // Limpiar referencia
            if camera == .back {
                self?.backAssetWriter = nil
            } else {
                self?.frontAssetWriter = nil
            }
        }
    }

    private func newTempFileURL(camera: AVCaptureDevice.Position) -> URL {
        let prefix = camera == .back ? "back" : "front"
        let tempDir = FileManager.default.temporaryDirectory
        let fileName = "\(prefix)-\(UUID().uuidString).mp4"
        return tempDir.appendingPathComponent(fileName)
    }

    private func cleanupOldClips(for camera: AVCaptureDevice.Position) {
        var files = camera == .back ? backTempClipURLs : frontTempClipURLs

        // Mantener solo los clips necesarios para los últimos 30 segundos
        while files.count > 3 { // Mantener 3 clips (≈30 segundos)
            if let oldURL = files.first {
                try? FileManager.default.removeItem(at: oldURL)
                files.removeFirst()
            }
        }

        if camera == .back {
            backTempClipURLs = files
        } else {
            frontTempClipURLs = files
        }
    }

    func saveLast30Seconds(completion: @escaping ([URL]?, Error?) -> Void) {
        bufferQueue.async {
            // Finalizar clips actuales
            self.finishCurrentClip(for: .back)
            self.finishCurrentClip(for: .front)

            // Obtener los clips más recientes
            let backClips: [URL]
            if self.backTempClipURLs.count > 2 {
                backClips = Array(self.backTempClipURLs.suffix(2))
            } else {
                backClips = self.backTempClipURLs
            }
            let frontClips: [URL]
            if self.frontTempClipURLs.count > 2 {
                frontClips = Array(self.frontTempClipURLs.suffix(2))
            } else {
                frontClips = self.frontTempClipURLs
            }

            completion([backClips, frontClips].flatMap { $0 }, nil)
        }
    }

    func saveAllVideo(completion: @escaping ([URL]?, Error?) -> Void) {
        bufferQueue.async {
            self.finishCurrentClip(for: .back)
            self.finishCurrentClip(for: .front)
            completion([self.backTempClipURLs, self.frontTempClipURLs].flatMap { $0 }, nil)
        }
    }
}

//extension CameraBufferManager: AVCaptureVideoDataOutputSampleBufferDelegate {
//    func captureOutput(_ output: AVCaptureOutput,
//                      didOutput sampleBuffer: CMSampleBuffer,
//                      from connection: AVCaptureConnection) {
//
//        // Check if we need to start a new clip
//        if assetWriter == nil || Date().timeIntervalSince(lastClipStartTime ?? Date()) > clipDuration {
//            startNewClip(sampleBuffer: sampleBuffer)
//        }
//
//        // Write the sample buffer if ready
//        if let writer = assetWriter,
//           writer.status == .writing,
//           let input = videoWriterInput,
//           input.isReadyForMoreMediaData {
//
//            input.append(sampleBuffer)
//        }
//    }
//
//    private func startNewClip2(sampleBuffer: CMSampleBuffer) {
//        bufferQueue.async {
//            // Finish current writing if any
//            self.finishCurrentClip()
//
//            // Create new file URL
//            let fileURL = self.newTempFileURL()
//
//            // Setup new asset writer
//            do {
//                self.assetWriter = try AVAssetWriter(outputURL: fileURL, fileType: .mp4)
//                self.currentVideoFile = fileURL
//                self.lastClipStartTime = Date()
//
//                let videoSettings1 = self.backVideoDataOutput.recommendedVideoSettingsForAssetWriter(writingTo: .mp4)
//                let videoSettings2 = self.frontVideoDataOutput.recommendedVideoSettingsForAssetWriter(writingTo: .mp4)
//
//                let videoInput = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings1)
//                videoInput.expectsMediaDataInRealTime = true
//
//                if self.assetWriter?.canAdd(videoInput) == true {
//                    self.assetWriter?.add(videoInput)
//                    self.videoWriterInput = videoInput
//                }
//
//                self.assetWriter?.startWriting()
//                self.assetWriter?.startSession(atSourceTime: CMSampleBufferGetPresentationTimeStamp(sampleBuffer))
//
//                // Manage the buffer of files
//                self.tempClipURLs.append(fileURL)
//                self.cleanupOldClips()
//
//            } catch {
//                print("Error starting new clip: \(error)")
//            }
//        }
//    }
//
//    private func finishCurrentClip2() {
//        guard let writer = assetWriter, writer.status == .writing else { return }
//
//        videoWriterInput?.markAsFinished()
//        writer.finishWriting { [weak self] in
//            if writer.status == .completed {
//                print("Clip finished successfully")
//            } else {
//                print("Clip finished with error: \(writer.error?.localizedDescription ?? "unknown")")
//                try? FileManager.default.removeItem(at: writer.outputURL)
//            }
//        }
//    }
//
//    private func startNewClip(sampleBuffer: CMSampleBuffer) {
//        bufferQueue.async {
//            // Finish current writing if any
//            self.finishCurrentClip()
//
//            // Create new file URL
//            let fileURL = self.newTempFileURL()
//
//            // Setup new asset writer
//            do {
//                self.assetWriter = try AVAssetWriter(outputURL: fileURL, fileType: .mp4)
//                self.currentVideoFile = fileURL
//                self.lastClipStartTime = Date()
//
//                let videoSettings = self.videoOutput.recommendedVideoSettingsForAssetWriter(writingTo: .mp4)
//
//                let videoInput = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
//                videoInput.expectsMediaDataInRealTime = true
//
//                if self.assetWriter?.canAdd(videoInput) == true {
//                    self.assetWriter?.add(videoInput)
//                    self.videoWriterInput = videoInput
//                }
//
//                self.assetWriter?.startWriting()
//                self.assetWriter?.startSession(atSourceTime: CMSampleBufferGetPresentationTimeStamp(sampleBuffer))
//
//                // Manage the buffer of files
//                self.tempClipURLs.append(fileURL)
//                self.cleanupOldClips()
//
//            } catch {
//                print("Error starting new clip: \(error)")
//            }
//        }
//    }

//    private func finishCurrentClip() {
//        guard let writer = assetWriter, writer.status == .writing else { return }
//
//        videoWriterInput?.markAsFinished()
//        writer.finishWriting { [weak self] in
//            if writer.status == .completed {
//                print("Clip finished successfully")
//            } else {
//                print("Clip finished with error: \(writer.error?.localizedDescription ?? "unknown")")
//                try? FileManager.default.removeItem(at: writer.outputURL)
//            }
//        }
//    }

//    private func newTempFileURL() -> URL {
//        let tempDir = FileManager.default.temporaryDirectory
//        let fileName = UUID().uuidString + ".mp4"
//        return tempDir.appendingPathComponent(fileName)
//    }
//
//    private func cleanupOldClips() {
//        // Keep only clips that might be needed for the last 60 seconds
//        while tempClipURLs.count > 2 { // Keep current and previous clip
//            let oldURL = tempClipURLs.removeFirst()
//            try? FileManager.default.removeItem(at: oldURL)
//        }
//    }
//}

extension CameraBufferManager {
    func saveLast60Seconds(completion: @escaping (URL?, Error?) -> Void) {
        captureSession.stopRunning()
        bufferQueue.async {
//            self.finishCurrentClip()

            // Get the most recent clips (up to 60 seconds)
            let clips = self.frontTempClipURLs.sorted(by: { $0.lastPathComponent > $1.lastPathComponent })

            // Create a composition with the relevant portions
            let composition = AVMutableComposition()
            guard let videoTrack = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid) else {
                DispatchQueue.main.async { completion(nil, NSError(domain: "VideoError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Could not create video track"])) }
                return
            }

            var currentTime = CMTime.zero
            var totalDuration = CMTime.zero
            var clipsToDelete = [URL]()

            for clipURL in clips {
                let asset = AVAsset(url: clipURL)
                guard let clipVideoTrack = asset.tracks(withMediaType: .video).first else { continue }

                let clipDuration = asset.duration
                let timeToTake = min(clipDuration, CMTime(seconds: self.clipDuration - totalDuration.seconds, preferredTimescale: 600))

                if timeToTake.seconds <= 0 { break }

                do {
                    try videoTrack.insertTimeRange(CMTimeRange(start: clipDuration - timeToTake, duration: timeToTake),
                                                  of: clipVideoTrack,
                                                  at: currentTime)
                    currentTime = currentTime + timeToTake
                    totalDuration = totalDuration + timeToTake
                    clipsToDelete.append(clipURL)
                } catch {
                    print("Error adding clip: \(error)")
                }

                if totalDuration.seconds >= self.clipDuration {
                    break
                }
            }

            // Export the final video
            let exportURL = FileManager.default.temporaryDirectory.appendingPathComponent("last60sec-\(Date().timeIntervalSince1970).mp4")

            guard let exporter = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetHighestQuality) else {
                DispatchQueue.main.async { completion(nil, NSError(domain: "VideoError", code: -2, userInfo: [NSLocalizedDescriptionKey: "Could not create exporter"])) }
                return
            }

            exporter.outputURL = exportURL
            exporter.outputFileType = .mp4
            exporter.shouldOptimizeForNetworkUse = true

            exporter.exportAsynchronously {
                // Clean up temp files
                for url in clipsToDelete {
                    try? FileManager.default.removeItem(at: url)
                }

                DispatchQueue.main.async {
                    if exporter.status == .completed {
                        completion(exportURL, nil)
                    } else {
                        completion(nil, exporter.error)
                    }
                }
            }
        }
    }
}
