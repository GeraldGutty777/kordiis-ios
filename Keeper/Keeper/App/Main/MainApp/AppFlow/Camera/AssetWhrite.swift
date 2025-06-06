//
//  AssetWhrite.swift
//  Keeper
//
//  Created by Ignacio Arias on 23/05/2025.
//

import AVFoundation
import UIKit
import ReplayKit
import Photos

final class Last3AssetWriter {

    static let shared = Last3AssetWriter()

    private var currentItems: [AVAssetWriter] = []
    private var currentPaths: [URL] = []

    var countOfItems: Int {
        currentPaths.count
    }

    func addAsset(asset: AVAssetWriter?, result: @escaping(() -> Void)) {
        guard let asset else { return }
        if currentItems.count == 3 {
            _ = currentItems[2]
//            saveAsset(asset: eventToSave, result: result)
            currentItems.removeLast()
        }
        currentItems.append(asset)
    }

    func addPath(path: URL) {
        if currentPaths.count == 3 {
            let lastPath = currentPaths[0]
            removePath(path: lastPath)
            currentPaths.removeFirst()
        }
        currentPaths.append(path)
    }

    private func removePath(path: URL) {
        let filemanager = FileManager.default
        do {
            print(filemanager.fileExists(atPath: path.path))
            try filemanager.removeItem(at: path)
            print("Archivo eliminado exitosamente.")
        } catch {
            print("Error al eliminar el archivo:", error)
        }
        
    }
}

class AssetWriter {
    private var assetWriter: AVAssetWriter?
    private var videoInput: AVAssetWriterInput?
    private var audioInput: AVAssetWriterInput?
    private let fileName: String

    private var videoBuffers: [CMSampleBuffer] = []
    private var audioBuffers: [CMSampleBuffer] = []
    private let maxDuration: CMTime = CMTime(seconds: 10, preferredTimescale: 600)
    private var lastVideoTimestamp: CMTime?

    let writeQueue = DispatchQueue(label: "writeQueue")

    init(fileName: String) {
        self.fileName = fileName
    }

    private var videoDirectoryPath: URL {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return dir.appendingPathComponent("Videos")
    }

    private var filePath: URL {
        print("Esta es la url final: \(videoDirectoryPath.appendingPathComponent( "KordiisApp_" + fileName))")
        return videoDirectoryPath.appendingPathComponent( "KordiisApp_" + fileName)
    }

    private func setupWriter(buffer: CMSampleBuffer) {
        if FileManager.default.fileExists(atPath: videoDirectoryPath.path) {
            do {
                try FileManager.default.removeItem(atPath: videoDirectoryPath.path)
            } catch {
                print("fail to removeItem")
            }
        }
        do {
            try FileManager.default.createDirectory(atPath: videoDirectoryPath.path, withIntermediateDirectories: true, attributes: nil)
        } catch {
            print("fail to createDirectory")
        }

        self.assetWriter = try? AVAssetWriter(outputURL: filePath, fileType: .mp4)

        let writerOutputSettings = [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: UIScreen.main.bounds.width,
            AVVideoHeightKey: UIScreen.main.bounds.height,
            ] as [String : Any]

        self.videoInput = AVAssetWriterInput(mediaType: .video, outputSettings: writerOutputSettings)
        self.videoInput?.expectsMediaDataInRealTime = true

        guard let format = CMSampleBufferGetFormatDescription(buffer),
            let stream = CMAudioFormatDescriptionGetStreamBasicDescription(format) else {
                print("fail to setup audioInput")
                return
        }

        let audioOutputSettings = [
            AVFormatIDKey : kAudioFormatMPEG4AAC,
            AVNumberOfChannelsKey : stream.pointee.mChannelsPerFrame,
            AVSampleRateKey : stream.pointee.mSampleRate,
            AVEncoderBitRateKey : 64000
            ] as [String : Any]

        self.audioInput = AVAssetWriterInput(mediaType: .audio, outputSettings: audioOutputSettings)
        self.audioInput?.expectsMediaDataInRealTime = true

        if let videoInput = self.videoInput, (self.assetWriter?.canAdd(videoInput))! {
            self.assetWriter?.add(videoInput)
        }

        if  let audioInput = self.audioInput, (self.assetWriter?.canAdd(audioInput))! {
            self.assetWriter?.add(audioInput)
        }

        let startTime = CMSampleBufferGetPresentationTimeStamp(buffer)
        self.assetWriter?.startWriting()
        self.assetWriter?.startSession(atSourceTime: startTime)
    }

    public func write(buffer: CMSampleBuffer, bufferType: RPSampleBufferType) {
        writeQueue.sync {
            if assetWriter == nil {
//                if bufferType == .audioApp {
                    setupWriter(buffer: buffer)
//                }
            }
            if self.assetWriter?.status == .failed {
                print("assetWriter status: failed error: \(String(describing: self.assetWriter?.error))")
                return
            }

            if CMSampleBufferDataIsReady(buffer) == true {
                let timestamp = CMSampleBufferGetPresentationTimeStamp(buffer)

                switch bufferType {
                case .video:
                    if videoBuffers.count == 0 {
                        lastVideoTimestamp = timestamp
                    }
                    if videoInput?.isReadyForMoreMediaData == true {
                        videoInput?.append(buffer)
                    }
                    print("Cantidad de video en buffer: \(videoBuffers.count)")
                    appendAndTrim(&videoBuffers, newBuffer: buffer, currentTime: timestamp)
                case .audioApp:
                    audioInput?.append(buffer)
                    appendAndTrim(&audioBuffers, newBuffer: buffer, currentTime: timestamp)
                default:
                    break
                }
            }
        }
    }

    private func appendAndTrim(_ bufferArray: inout [CMSampleBuffer], newBuffer: CMSampleBuffer, currentTime: CMTime) {
        bufferArray.append(newBuffer)

        let lowerBound = CMTimeSubtract(currentTime, maxDuration)

        // Filtrar: remover buffers más viejos que 60s desde el último
        while let first = bufferArray.first {
            let ts = CMSampleBufferGetPresentationTimeStamp(first)
            if ts < lowerBound {
                bufferArray.removeFirst()
            } else {
                break
            }
        }
    }

    public func finishWriting(result: @escaping(() -> Void)) {
//        videoInput?.markAsFinished()
        writeQueue.sync {
            self.assetWriter?.finishWriting(completionHandler: {
                print("✅ finishWriting completado")
                self.saveVideoToGallery(from: self.filePath) { success in
                    if success {
                        result()
                    }
                }
//                PHPhotoLibrary.shared().performChanges({
//                    PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: self.filePath)
//                }) { [weak self] saved, error in
//                    if saved {
//                        print("✅ Video guardado en galería")
//                        result()
//                    } else {
//                        print("❌ Error guardando: \(error?.localizedDescription ?? "desconocido")")
//                    }
//                }
            })
        }
    }

//    public func finishWriting(result: @escaping (() -> Void)) {
//        for buffer in videoBuffers {
//            let ts = CMSampleBufferGetPresentationTimeStamp(buffer)
//            print("📹 Video buffer timestamp: \(CMTimeGetSeconds(ts))")
//        }
//        let allTimestamps = videoBuffers.map { CMTimeGetSeconds(CMSampleBufferGetPresentationTimeStamp($0)) }
//        for (i, ts) in allTimestamps.dropFirst().enumerated() {
//            let diff = ts - allTimestamps[i]
//            if diff > 1.0 {
//                print("⚠️ Salto detectado entre frame \(i) y \(i+1): \(diff)s")
//                // Opcional: recortar desde aquí si hay un hueco
//            }
//        }
////        if let path = self.assetWriter?.outputURL.path, FileManager.default.fileExists(atPath: path) {
////            print("✅ El archivo existe")
////        } else {
////            print("❌ El archivo no existe en la ruta proporcionada")
////        }
//        writeQueue.async {
//            guard let writer = self.assetWriter else { return }
//
//            writer.startWriting()
//
//            // Get base time from first video frame
//            guard let firstBuffer = self.videoBuffers.first else { return }
//            let startTime = CMSampleBufferGetPresentationTimeStamp(firstBuffer)
//            writer.startSession(atSourceTime: startTime)
//
//            let group = DispatchGroup()
//
//            if let videoInput = self.videoInput {
//                group.enter()
//                videoInput.requestMediaDataWhenReady(on: self.writeQueue) {
//                    for buffer in self.videoBuffers {
//                        while !videoInput.isReadyForMoreMediaData {
//                            usleep(1000) // espera activa breve (1 ms)
//                        }
////                        if videoInput.isReadyForMoreMediaData {
//                            videoInput.append(buffer)
////                        }
//                    }
//                    videoInput.markAsFinished()
//                    group.leave()
//                }
//            }
//
////            if let audioInput = self.audioInput {
////                group.enter()
////                audioInput.requestMediaDataWhenReady(on: self.writeQueue) {
////                    for buffer in self.audioBuffers {
////                        if audioInput.isReadyForMoreMediaData {
////                            audioInput.append(buffer)
////                        }
////                    }
////                    audioInput.markAsFinished()
////                    group.leave()
////                }
////            }
//
//            group.notify(queue: self.writeQueue) {
////                writer.finishWriting {
////                    print("✅ Finalizó grabación circular de últimos 60s")
////                    result()
////                }
//                writer.finishWriting(completionHandler: {
//                    print("✅ finishWriting completado")
//                    PHPhotoLibrary.shared().performChanges({
//                        PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: self.filePath)
//                    }) { saved, error in
//                        if saved {
//                            print("✅ Video guardado en galería")
//                        } else {
//                            print("❌ Error guardando: \(error?.localizedDescription ?? "desconocido")")
//                        }
//                        if saved {
//                            result()
//                        }
//                    }
//                })
//            }
//        }
//    }

    func saveVideoToGallery(from fileURL: URL, completion: @escaping (Bool) -> Void) {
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
                    print("❌ Error al guardar en galería: \(error.localizedDescription)")
                    completion(false)
                } else {
                    print("✅ Guardado correctamente en galería")
                    completion(true)
                }
            }
        }
    }
}

extension UIApplication {
    class func getTopViewController(base: UIViewController? = UIApplication.shared.keyWindow?.rootViewController) -> UIViewController? {

        if let nav = base as? UINavigationController {
            return getTopViewController(base: nav.visibleViewController)

        } else if let tab = base as? UITabBarController, let selected = tab.selectedViewController {
            return getTopViewController(base: selected)

        } else if let presented = base?.presentedViewController {
            return getTopViewController(base: presented)
        }
        return base
    }
}
