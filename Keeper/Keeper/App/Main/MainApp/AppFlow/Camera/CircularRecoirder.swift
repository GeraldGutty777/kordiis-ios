//
//  CircularRecoirder.swift
//  Keeper
//
//  Created by Ignacio Arias on 26/05/2025.
//

import Foundation
import AVFoundation
import ReplayKit
import Photos

class CircularRecorder {
    private let writeQueue = DispatchQueue(label: "CircularRecorder.WriteQueue")

    private var videoBuffers: [CMSampleBuffer] = []
    private var audioBuffers: [CMSampleBuffer] = []

    private var assetWriter: AVAssetWriter?
    private var videoInput: AVAssetWriterInput?
    private var audioInput: AVAssetWriterInput?

    private let maxDuration = CMTime(seconds: 10, preferredTimescale: 600)
    private var lastTimestamp: CMTime?

    private var outputURL: URL {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let videoDir = dir.appendingPathComponent("Videos", isDirectory: true)
        try? FileManager.default.createDirectory(at: videoDir, withIntermediateDirectories: true)
        return videoDir.appendingPathComponent(UUID().uuidString + ".mp4")
    }

    public func write(buffer: CMSampleBuffer, bufferType: RPSampleBufferType) {
        writeQueue.sync {
            let timestamp = CMSampleBufferGetPresentationTimeStamp(buffer)
            lastTimestamp = timestamp
            switch bufferType {
            case .video:
                print(videoBuffers.count)
                appendAndTrim(&videoBuffers, newBuffer: buffer, currentTime: timestamp)
            case .audioApp:
                appendAndTrim(&audioBuffers, newBuffer: buffer, currentTime: timestamp)
            default:
                break
            }
        }
    }

    private func appendAndTrim(_ bufferArray: inout [CMSampleBuffer], newBuffer: CMSampleBuffer, currentTime: CMTime) {
        if let last = bufferArray.last {
            let lastTS = CMSampleBufferGetPresentationTimeStamp(last)
            let diff = CMTimeSubtract(currentTime, lastTS)
            if CMTimeGetSeconds(diff) > 1 {
                print("⛔️ Salto grande entre buffers: \(CMTimeGetSeconds(diff))s")
            }
        }

        bufferArray.append(newBuffer)

        let lowerBound = CMTimeSubtract(currentTime, maxDuration)

        while let first = bufferArray.first {
            let ts = CMSampleBufferGetPresentationTimeStamp(first)
            if ts < lowerBound {
                bufferArray.removeFirst()
            } else {
                break
            }
        }
    }

    public func finishWriting(completion: @escaping (URL?) -> Void) {
        writeQueue.async {
            guard self.videoBuffers.count > 1 else {
                print("🚫 No hay suficientes buffers para escribir")
                completion(nil)
                return
            }

            let fileURL = self.outputURL

            do {
                self.assetWriter = try AVAssetWriter(outputURL: fileURL, fileType: .mp4)

                // Video input
                let videoSettings: [String: Any] = [
                    AVVideoCodecKey: AVVideoCodecType.h264,
                    AVVideoWidthKey: 720,
                    AVVideoHeightKey: 1280
                ]
                self.videoInput = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
                self.videoInput?.expectsMediaDataInRealTime = false

                // Audio input
                let audioSettings: [String: Any] = [
                    AVFormatIDKey: kAudioFormatMPEG4AAC,
                    AVNumberOfChannelsKey: 1,
                    AVSampleRateKey: 44100,
                    AVEncoderBitRateKey: 64000
                ]
                self.audioInput = AVAssetWriterInput(mediaType: .audio, outputSettings: audioSettings)
                self.audioInput?.expectsMediaDataInRealTime = false

                guard let writer = self.assetWriter,
                      let videoInput = self.videoInput, writer.canAdd(videoInput),
                      let audioInput = self.audioInput, writer.canAdd(audioInput) else {
                    print("🚫 No se pudieron agregar inputs al writer")
                    completion(nil)
                    return
                }

                writer.add(videoInput)
                writer.add(audioInput)

                guard let firstTimestamp = CMSampleBufferGetPresentationTimeStamp(self.videoBuffers.first!) as CMTime? else {
                    print("🚫 No se pudo obtener el primer timestamp")
                    completion(nil)
                    return
                }

                writer.startWriting()
                writer.startSession(atSourceTime: firstTimestamp)

                let group = DispatchGroup()

                // Write video
                group.enter()
                videoInput.requestMediaDataWhenReady(on: self.writeQueue) {
                    for buffer in self.videoBuffers {
                        while !videoInput.isReadyForMoreMediaData {}
                        videoInput.append(buffer)
                    }
                    videoInput.markAsFinished()
                    group.leave()
                }

                // Write audio
                group.enter()
                audioInput.requestMediaDataWhenReady(on: self.writeQueue) {
                    for buffer in self.audioBuffers {
                        while !audioInput.isReadyForMoreMediaData {}
                        audioInput.append(buffer)
                    }
                    audioInput.markAsFinished()
                    group.leave()
                }

                group.notify(queue: self.writeQueue) {
                    writer.finishWriting {
                        if writer.status == .completed {
                            print("✅ Video guardado en: \(fileURL.path)")

                            self.saveVideoToGallery(from: fileURL) { success in
                                if success {
                                    print("📷 Video guardado en galería")
                                }
                                self.cleanup()
                                completion(success ? fileURL : nil)
                            }
                        } else {
                            print("❌ Fallo al finalizar el writer: \(writer.error?.localizedDescription ?? "")")
                            self.cleanup()
                            completion(nil)
                        }
                    }
                }

            } catch {
                print("❌ Error creando writer: \(error.localizedDescription)")
                completion(nil)
            }
        }
    }

    private func saveVideoToGallery(from fileURL: URL, completion: @escaping (Bool) -> Void) {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            print("🚫 El archivo no existe en: \(fileURL.path)")
            completion(false)
            return
        }

        PHPhotoLibrary.requestAuthorization { status in
            guard status == .authorized || status == .limited else {
                print("🚫 Sin permisos para acceder a la galería")
                completion(false)
                return
            }

            PHPhotoLibrary.shared().performChanges({
                PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: fileURL)
            }) { success, error in
                if let error = error {
//                    print("❌ Error al guardar en galería: \(error.localizedDescription)")
                    completion(false)
                } else {
//                    print("✅ Guardado correctamente en galería")
                    completion(true)
                }
            }
        }
    }

    private func cleanup() {
        self.assetWriter = nil
        self.videoInput = nil
        self.audioInput = nil
        self.videoBuffers.removeAll()
        self.audioBuffers.removeAll()
    }

    public func reset() {
        writeQueue.sync {
            cleanup()
        }
    }
}
