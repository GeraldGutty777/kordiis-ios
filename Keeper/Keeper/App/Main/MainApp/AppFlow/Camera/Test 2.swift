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
    private var clipDuration: TimeInterval = 10.0 // 60 seconds buffer
    private var tempClipURLs: [URL] = []

    override init() {
        super.init()
//        setupCamera()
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
}

extension CameraBufferManager: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput,
                      didOutput sampleBuffer: CMSampleBuffer,
                      from connection: AVCaptureConnection) {

        // Check if we need to start a new clip
        if assetWriter == nil || Date().timeIntervalSince(lastClipStartTime ?? Date()) > clipDuration {
            startNewClip(sampleBuffer: sampleBuffer)
        }

        // Write the sample buffer if ready
        if let writer = assetWriter,
           writer.status == .writing,
           let input = videoWriterInput,
           input.isReadyForMoreMediaData {

            input.append(sampleBuffer)
        }
    }

    private func startNewClip(sampleBuffer: CMSampleBuffer) {
        bufferQueue.async {
            // Finish current writing if any
            self.finishCurrentClip()

            // Create new file URL
            let fileURL = self.newTempFileURL()

            // Setup new asset writer
            do {
                self.assetWriter = try AVAssetWriter(outputURL: fileURL, fileType: .mp4)
                self.currentVideoFile = fileURL
                self.lastClipStartTime = Date()

                let videoSettings = self.videoOutput.recommendedVideoSettingsForAssetWriter(writingTo: .mp4)

                let videoInput = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
                videoInput.expectsMediaDataInRealTime = true

                if self.assetWriter?.canAdd(videoInput) == true {
                    self.assetWriter?.add(videoInput)
                    self.videoWriterInput = videoInput
                }

                self.assetWriter?.startWriting()
                self.assetWriter?.startSession(atSourceTime: CMSampleBufferGetPresentationTimeStamp(sampleBuffer))

                // Manage the buffer of files
                self.tempClipURLs.append(fileURL)
                self.cleanupOldClips()

            } catch {
                print("Error starting new clip: \(error)")
            }
        }
    }

    private func finishCurrentClip() {
        guard let writer = assetWriter, writer.status == .writing else { return }

        videoWriterInput?.markAsFinished()
        writer.finishWriting { [weak self] in
            if writer.status == .completed {
                print("Clip finished successfully")
            } else {
                print("Clip finished with error: \(writer.error?.localizedDescription ?? "unknown")")
                try? FileManager.default.removeItem(at: writer.outputURL)
            }
        }
    }

    private func newTempFileURL() -> URL {
        let tempDir = FileManager.default.temporaryDirectory
        let fileName = UUID().uuidString + ".mp4"
        return tempDir.appendingPathComponent(fileName)
    }

    private func cleanupOldClips() {
        // Keep only clips that might be needed for the last 60 seconds
        while tempClipURLs.count > 2 { // Keep current and previous clip
            let oldURL = tempClipURLs.removeFirst()
            try? FileManager.default.removeItem(at: oldURL)
        }
    }
}

extension CameraBufferManager {
    func saveLast60Seconds(completion: @escaping (URL?, Error?) -> Void) {
        captureSession.stopRunning()
        bufferQueue.async {
            self.finishCurrentClip()

            // Get the most recent clips (up to 60 seconds)
            let clips = self.tempClipURLs.sorted(by: { $0.lastPathComponent > $1.lastPathComponent })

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
