//
//  Test.swift
//  Keeper
//
//  Created by Ignacio Arias on 23/05/2025.
//

import UIKit

import AVFoundation
import Photos
import ReplayKit


public class CircularAssetWriter {
    private let writeQueue = DispatchQueue(label: "CircularAssetWriter.WriteQueue")

    private var assetWriter: AVAssetWriter?
    private var videoInput: AVAssetWriterInput?
    private var audioInput: AVAssetWriterInput?

    private var videoBuffers: [CMSampleBuffer] = []
    private var audioBuffers: [CMSampleBuffer] = []

    private let maxDuration: CMTime = CMTime(seconds: 10, preferredTimescale: 600)
    private var lastVideoTimestamp: CMTime?

    private var fileName: String = UUID().uuidString + ".mp4"

    private var videoDirectoryPath: URL {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return dir.appendingPathComponent("Videos")
    }

    private var filePath: URL {
        return videoDirectoryPath.appendingPathComponent("KeeperApp_" + fileName)
    }

    private var timer: Timer?
    var counter: Int = 0
    var isVideoGettinGEdited = false

    // MARK: – Escribir buffers en memoria -

    public func write(buffer: CMSampleBuffer, bufferType: RPSampleBufferType) {
        writeQueue.sync {
            // Si no hay writer, lo inicializo en el momento adecuado según el tipo de buffer
            if assetWriter == nil {
                if bufferType == .video {
                    // Si es buffer de video, inicializo el writer solo con video
                    setupWriterForVideo(firstVideoBuffer: buffer)
                } else if bufferType == .audioApp {
                    // Si es buffer de audio y todavía no tengo writer, puedo posponer la inicialización
                    // (podría ignorar este audio si aún no hay video, o
                    // podrías decidir crear el writer con un timestamp de audio,
                    // pero normalmente se arma en la primera aparición de video)
                    return
                }
            }

            // Si falló la inicialización previa, corto
            if assetWriter?.status == .failed {
                print("assetWriter status: failed error: \(String(describing: assetWriter?.error))")
                return
            }

            guard CMSampleBufferDataIsReady(buffer) else { return }
            let timestamp = CMSampleBufferGetPresentationTimeStamp(buffer)

            switch bufferType {
            case .video:
                if videoBuffers.isEmpty {
                    lastVideoTimestamp = timestamp
                }
                videoBuffers.append(buffer)
                appendAndTrim(&videoBuffers, currentTime: timestamp)
                print("Cantidad de video buffer: \(videoBuffers.count)")

            case .audioApp:
                // Si aún no hay audioInput, lo inicializamos ahora que sabemos que llega audio
                if audioInput == nil {
                    setupAudioInput(fromAudioBuffer: buffer)
                }
                audioBuffers.append(buffer)
                appendAndTrim(&audioBuffers, currentTime: timestamp)
                print("Cantidad de audio buffer: \(audioBuffers.count)")

            default:
                break
            }
        }
    }

    // MARK: – Inicializar AVAssetWriter con video (sin audio todavía) -

    private func setupWriterForVideo(firstVideoBuffer: CMSampleBuffer) {
        // 1) Crear o limpiar carpeta “Videos”
        if FileManager.default.fileExists(atPath: videoDirectoryPath.path) {
            try? FileManager.default.removeItem(at: videoDirectoryPath)
        }
        try? FileManager.default.createDirectory(at: videoDirectoryPath, withIntermediateDirectories: true)

        // 2) Crear el AVAssetWriter
        do {
            assetWriter = try AVAssetWriter(outputURL: filePath, fileType: .mp4)
        } catch {
            print("❌ Error al crear AVAssetWriter: \(error)")
            return
        }

        // 3) Configurar videoInput usando la descripción de formato del buffer de video
        guard let formatDesc = CMSampleBufferGetFormatDescription(firstVideoBuffer) else {
            print("❌ No pude obtener formato de video")
            return
        }
        let dimensions = CMVideoFormatDescriptionGetDimensions(formatDesc)
        let videoSettings: [String: Any] = [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: Int(dimensions.width),
            AVVideoHeightKey: Int(dimensions.height)
        ]
        videoInput = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
        videoInput?.expectsMediaDataInRealTime = true

        // 4) Agregar videoInput al writer
        if let vIn = videoInput, assetWriter?.canAdd(vIn) == true {
            assetWriter?.add(vIn)
        }

        // 5) Iniciar escritura con el timestamp del primer buffer de video
        let startTime = CMSampleBufferGetPresentationTimeStamp(firstVideoBuffer)
        guard assetWriter?.startWriting() == true else {
            print("❌ startWriting falló: \(String(describing: assetWriter?.error))")
            return
        }
        assetWriter?.startSession(atSourceTime: startTime)

        // 6) Registrar bloque para drenar buffers de video cuando vIn esté listo
        registerVideoCallback()
    }

    @objc private func updateTimer() {
        counter += 1
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    func startTimer() {
        counter = 0
        timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(updateTimer), userInfo: nil, repeats: true)
    }

    // MARK: – Inicializar AVAssetWriterInput para audio, cuando llegue el primer buffer de audio -

    private func setupAudioInput(fromAudioBuffer: CMSampleBuffer) {
        guard let writer = assetWriter else { return }

        guard let formatDesc = CMSampleBufferGetFormatDescription(fromAudioBuffer),
              let streamDesc = CMAudioFormatDescriptionGetStreamBasicDescription(formatDesc)
        else {
            print("❌ No pude obtener formato de audio")
            return
        }

        let audioSettings: [String: Any] = [
            AVFormatIDKey: kAudioFormatMPEG4AAC,
            AVNumberOfChannelsKey: streamDesc.pointee.mChannelsPerFrame,
            AVSampleRateKey: streamDesc.pointee.mSampleRate,
            AVEncoderBitRateKey: 64000
        ]
        audioInput = AVAssetWriterInput(mediaType: .audio, outputSettings: audioSettings)
        audioInput?.expectsMediaDataInRealTime = true

        if let aIn = audioInput, writer.canAdd(aIn) {
            writer.add(aIn)
            registerAudioCallback()
        }
    }

    // MARK: – Registrar requestMediaDataWhenReady PARA VIDEO -
    private func registerVideoCallback() {
        guard let vIn = videoInput, let writer = assetWriter else { return }
        vIn.requestMediaDataWhenReady(on: writeQueue) { [weak self] in
            guard let self = self else { return }
            while vIn.isReadyForMoreMediaData {
                if self.videoBuffers.isEmpty {
                    break
                }
                let nextBuf = self.videoBuffers.removeFirst()
                if !vIn.append(nextBuf) {
                    print("⚠️ No pude append a videoInput: \(String(describing: writer.error))")
                    break
                }
            }
        }
    }

    // MARK: – Registrar requestMediaDataWhenReady PARA AUDIO -

    private func registerAudioCallback() {
        guard let aIn = audioInput, let writer = assetWriter else { return }
        aIn.requestMediaDataWhenReady(on: writeQueue) { [weak self] in
            guard let self = self else { return }
            while aIn.isReadyForMoreMediaData {
                if self.audioBuffers.isEmpty {
                    break
                }
                let nextBuf = self.audioBuffers.removeFirst()
                if !aIn.append(nextBuf) {
                    print("⚠️ No pude append a audioInput: \(String(describing: writer.error))")
                    break
                }
            }
        }
    }

    // MARK: – Eliminar buffers más viejos que maxDuration -

    private func appendAndTrim(_ bufferArray: inout [CMSampleBuffer], currentTime: CMTime) {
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

    // MARK: – Finalizar escritura -

    public func finishWriting(completion: @escaping (URL?) -> Void) {
        HUD.show()
        writeQueue.async {
            guard let writer = self.assetWriter else {
                print("❌ No hay writer creado; no se puede terminar.")
                completion(nil)
                return
            }
            guard writer.status == .writing else {
                print("❌ No puedo finishWriting: estado \(writer.status.rawValue)")
                completion(nil)
                return
            }

            self.stopTimer()
            self.videoInput?.markAsFinished()
            self.audioInput?.markAsFinished()

            print("Tiempo: \(self.counter)")
//            print("Cantidad de buffer: \(self.videoBuffers.count)")

            writer.finishWriting {
                DispatchQueue.main.async {
                    HUD.dismiss()
                    if writer.status == .completed {
                        print("✅ Video escrito en: \(self.filePath.path)")
                        completion(self.filePath)
                    } else {
                        print("❌ finishWriting falló: \(String(describing: writer.error))")
                        completion(nil)
                    }
                }
            }
        }
    }

    public func removeItem(path: URL) {
        do {
            try FileManager.default.removeItem(at: path)
//            print("🗑️ Archivo eliminado correctamente")
        } catch {
//            print("❌ Error al eliminar archivo: \(error)")
        }
    }
}

/*
// lista de contactos
var contacts = [CNContact]()
let keys = [CNContactFormatter.descriptorForRequiredKeys(for: .fullName)]
let request = CNContactFetchRequest(keysToFetch: keys)

let contactStore = CNContactStore()
do {
   try contactStore.enumerateContacts(with: request) {
       (contact, stop) in
       // Array containing all unified contacts from everywhere
       contacts.append(contact)
   }
}
catch {
   print("unable to fetch contacts")
}
*/

extension CircularAssetWriter {
    func saveVideo(
        at url: URL,
        startTime: Double,
        endTime:Double,
        fileName: String
    ) {
        let asset = AVURLAsset(url: url)
        let exportSession = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetHighestQuality)!
        let outputURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            .appendingPathComponent(fileName)
            .appendingPathExtension("mp4")
        // Remove existing file
        if FileManager.default.fileExists(atPath: outputURL.path) {
            do {
                try FileManager.default.removeItem(at: outputURL)
            } catch {
                print(error)
            }
        }
        exportSession.outputURL = outputURL
        exportSession.shouldOptimizeForNetworkUse = true
        exportSession.outputFileType = .mp4
        let start = CMTimeMakeWithSeconds(startTime, preferredTimescale: 1)
        let duration = CMTimeMakeWithSeconds(endTime-startTime, preferredTimescale: 1)
        let range = CMTimeRangeMake(start: start, duration: duration)
        print("Will Render \(fileName) from \(start.seconds) to \(duration)")
        exportSession.timeRange = range
        exportSession.exportAsynchronously {
            print("Did Render \(fileName) from \(start.seconds) to \(duration)")
            self.isVideoGettinGEdited = false
            switch exportSession.status {
            case .completed:
                PHPhotoLibrary.shared().performChanges({
                    PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: outputURL)
                }) { completed, error in
                    if let error = error {
                        print("Failed to save video in photos", error)
                        return
                    }
                    DispatchQueue.main.async {
                        if completed {
                            print("Video has been saved to your photos.")
                        } else {
                            print("Video saving has NOT been completed")
                        }
                    }
                }
                break
            case .failed:
                print("failed with:", exportSession.error ?? "no error")
                break
            case .cancelled: break
            default: break
            }
            self.removeItem(path: url)
        }
    }
}
