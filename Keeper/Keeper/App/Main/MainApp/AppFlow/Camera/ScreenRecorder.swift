//
//  ScreenRecorder.swift
//  Keeper
//
//  Created by Ignacio Arias on 29/05/2025.
//
import UIKit
import AVFoundation

struct Frame {
    let image: UIImage
    let timestamp: CFTimeInterval
}

class FrameBuffer {
    private let maxDuration: CFTimeInterval
    private var frames: [Frame] = []

    init(duration: CFTimeInterval) {
        self.maxDuration = duration
    }

    func add(_ frame: Frame) {
        frames.append(frame)
        cleanOldFrames()
    }

    func getFrames() -> [Frame] {
        return frames
    }

    private func cleanOldFrames() {
        let now = CACurrentMediaTime()
        frames = frames.filter { now - $0.timestamp <= maxDuration }
    }
}

class ScreenBufferRecorder {
    private var frameBuffer = FrameBuffer(duration: 10)
    private var displayLink: CADisplayLink?
    private weak var targetView: UIView?

    init(view: UIView, duration: CFTimeInterval = 10) {
        self.targetView = view
        self.frameBuffer = FrameBuffer(duration: duration)
    }

    func start() {
        displayLink = CADisplayLink(target: self, selector: #selector(captureFrame))
        displayLink?.add(to: .main, forMode: .common)
    }

    func stop() {
        displayLink?.invalidate()
        displayLink = nil
    }

    @objc private func captureFrame() {
        guard let view = targetView else { return }
        let renderer = UIGraphicsImageRenderer(size: view.bounds.size)
        let img = renderer.image { ctx in
            view.drawHierarchy(in: view.bounds, afterScreenUpdates: false)
        }
        let frame = Frame(image: img, timestamp: CACurrentMediaTime())
        frameBuffer.add(frame)
    }

    func exportBufferedVideo(completion: @escaping (URL?) -> Void) {
        let frames = frameBuffer.getFrames()
        guard let view = targetView, !frames.isEmpty else {
            completion(nil)
            return
        }

        let outputURL = ScreenBufferRecorder.generateOutputURL()
        let size = view.bounds.size
        let fps: Int32 = 30

        do {
            let writer = try AVAssetWriter(outputURL: outputURL, fileType: .mp4)
            let settings: [String: Any] = [
                AVVideoCodecKey: AVVideoCodecType.h264,
                AVVideoWidthKey: UIScreen.main.bounds.width,
                AVVideoHeightKey: UIScreen.main.bounds.height,
            ]

            let input = AVAssetWriterInput(mediaType: .video, outputSettings: settings)
            input.expectsMediaDataInRealTime = false

            let adaptor = AVAssetWriterInputPixelBufferAdaptor(
                assetWriterInput: input,
                sourcePixelBufferAttributes: [
                    kCVPixelBufferPixelFormatTypeKey as String: Int(kCVPixelFormatType_32ARGB),
                    kCVPixelBufferWidthKey as String: size.width,
                    kCVPixelBufferHeightKey as String: size.height
                ]
            )

            writer.add(input)
            writer.startWriting()
            writer.startSession(atSourceTime: .zero)

            let queue = DispatchQueue(label: "video.export.queue")
            input.requestMediaDataWhenReady(on: queue) {
                var frameCount = 0
                let frameDuration = CMTime(value: 1, timescale: fps)

                for frame in frames {
                    while !input.isReadyForMoreMediaData { usleep(1000) }
                    if let pixelBuffer = ScreenBufferRecorder.pixelBuffer(from: frame.image, size: size) {
                        let time = CMTime(value: CMTimeValue(frameCount), timescale: fps)
                        adaptor.append(pixelBuffer, withPresentationTime: time)
                        frameCount += 1
                    }
                }

                input.markAsFinished()
                writer.finishWriting {
                    completion(outputURL)
                }
            }
        } catch {
            print("Export error: \(error)")
            completion(nil)
        }
    }

    private static func pixelBuffer(from image: UIImage, size: CGSize) -> CVPixelBuffer? {
        var pxbuffer: CVPixelBuffer?
        let options = [kCVPixelBufferCGImageCompatibilityKey: kCFBooleanTrue,
                       kCVPixelBufferCGBitmapContextCompatibilityKey: kCFBooleanTrue] as CFDictionary

        let status = CVPixelBufferCreate(kCFAllocatorDefault,
                                         Int(size.width),
                                         Int(size.height),
                                         kCVPixelFormatType_32ARGB,
                                         options,
                                         &pxbuffer)

        guard status == kCVReturnSuccess, let buffer = pxbuffer else { return nil }
        CVPixelBufferLockBaseAddress(buffer, [])

        let context = CGContext(data: CVPixelBufferGetBaseAddress(buffer),
                                width: Int(size.width),
                                height: Int(size.height),
                                bitsPerComponent: 8,
                                bytesPerRow: CVPixelBufferGetBytesPerRow(buffer),
                                space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue)

        guard let ctx = context else {
            CVPixelBufferUnlockBaseAddress(buffer, [])
            return nil
        }

        UIGraphicsPushContext(ctx)
        image.draw(in: CGRect(origin: .zero, size: size))
        UIGraphicsPopContext()

        CVPixelBufferUnlockBaseAddress(buffer, [])
        return buffer
    }

    private static func generateOutputURL() -> URL {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let videoDir = dir.appendingPathComponent("Videos", isDirectory: true)
        try? FileManager.default.createDirectory(at: videoDir, withIntermediateDirectories: true)
        return videoDir.appendingPathComponent(UUID().uuidString + ".mp4")
    }
}
