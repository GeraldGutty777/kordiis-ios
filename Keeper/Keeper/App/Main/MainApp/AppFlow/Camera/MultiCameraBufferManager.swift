//
//  MultiCameraBufferManager.swift
//  Kordiis
//
//  Created by Ignacio Arias on 13/06/2025.
//

import AVFoundation

class MultiCameraBufferManager: NSObject {
    
    // Configuración de la sesión multi-cámara
    let multiCamSession = AVCaptureMultiCamSession()
    private var backCameraOutput: AVCaptureVideoDataOutput!
    private var frontCameraOutput: AVCaptureVideoDataOutput!
    
    // Escritores de video para cada cámara
    private var backAssetWriter: AVAssetWriter?
    private var frontAssetWriter: AVAssetWriter?
    
    // Archivos temporales para cada flujo
    private var backTempFiles = [URL]()
    private var frontTempFiles = [URL]()
    
    // Duración del búfer (30 segundos)
    private let bufferDuration: TimeInterval = 10.0
    
    override init() {
        super.init()
//        setupMultiCameraSession()
    }
    
    func setupMultiCameraSession() {
        // Configurar cámara trasera
        guard let backCamera = AVCaptureDevice.default(.builtInWideAngleCamera,
                                          for: .video,
                                          position: .back),
              let backInput = try? AVCaptureDeviceInput(device: backCamera) else {
            fatalError("No se pudo configurar la cámara trasera")
        }
        
        // Configurar cámara frontal
        guard let frontCamera = AVCaptureDevice.default(.builtInWideAngleCamera,
                                           for: .video,
                                           position: .front),
              let frontInput = try? AVCaptureDeviceInput(device: frontCamera) else {
            fatalError("No se pudo configurar la cámara frontal")
        }
        
        // Configurar salidas de video
        backCameraOutput = AVCaptureVideoDataOutput()
        frontCameraOutput = AVCaptureVideoDataOutput()
        
        // Añadir entradas a la sesión
        if multiCamSession.canAddInput(backInput) {
            multiCamSession.addInput(backInput)
        }
        
        if multiCamSession.canAddInput(frontInput) {
            multiCamSession.addInput(frontInput)
        }
        
        // Configurar colas de procesamiento
        let backQueue = DispatchQueue(label: "com.backcamera.queue")
        let frontQueue = DispatchQueue(label: "com.frontcamera.queue")
        
        backCameraOutput.setSampleBufferDelegate(self, queue: backQueue)
        frontCameraOutput.setSampleBufferDelegate(self, queue: frontQueue)
        
        // Añadir salidas a la sesión
        if multiCamSession.canAddOutput(backCameraOutput) {
            multiCamSession.addOutput(backCameraOutput)
        }
        
        if multiCamSession.canAddOutput(frontCameraOutput) {
            multiCamSession.addOutput(frontCameraOutput)
        }
        
        // Iniciar la sesión
        multiCamSession.startRunning()
    }

    private func createAssetWriter(for position: AVCaptureDevice.Position) -> AVAssetWriter? {
        let outputURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(position == .back ? "back" : "front")-\(UUID().uuidString).mp4")
        
        do {
            let writer = try AVAssetWriter(url: outputURL, fileType: .mp4)
            
            // Configuración del escritor según la cámara
            let settings = position == .back
                ? [AVVideoCodecKey: AVVideoCodecType.h264,
                   AVVideoWidthKey: 1920,
                   AVVideoHeightKey: 1080]
                : [AVVideoCodecKey: AVVideoCodecType.h264,
                   AVVideoWidthKey: 1280,
                   AVVideoHeightKey: 720]
            
            let input = AVAssetWriterInput(mediaType: .video, outputSettings: settings)
            input.expectsMediaDataInRealTime = true
            
            if writer.canAdd(input) {
                writer.add(input)
                return writer
            }
        } catch {
            print("Error creando AssetWriter: \(error)")
        }
        return nil
    }
    
    func saveLast30Seconds(completion: @escaping ([URL]?, Error?) -> Void) {
        // Lógica para combinar los últimos 30 segundos de ambas cámaras
        // y guardar el video resultante
    }

}

extension MultiCameraBufferManager: AVCaptureVideoDataOutputSampleBufferDelegate {
    
    func captureOutput(_ output: AVCaptureOutput,
                      didOutput sampleBuffer: CMSampleBuffer,
                      from connection: AVCaptureConnection) {
        
        // Determinar de qué cámara viene el buffer
        let isBackCamera = output == backCameraOutput
        
        // Gestionar escritores para cada cámara
        var currentWriter = isBackCamera ? backAssetWriter : frontAssetWriter
        var currentFiles = isBackCamera ? backTempFiles : frontTempFiles
        
        // Iniciar nuevo escritor si es necesario
        if currentWriter == nil {
            currentWriter = createAssetWriter(for: isBackCamera ? .back : .front)
            if let writer = currentWriter, let _ = writer.inputs.first {
                writer.startWriting()
                writer.startSession(atSourceTime: CMSampleBufferGetPresentationTimeStamp(sampleBuffer))
                
                // Guardar URL del archivo temporal
                if isBackCamera {
                    backAssetWriter = writer
                    backTempFiles.append(writer.outputURL)
                } else {
                    frontAssetWriter = writer
                    frontTempFiles.append(writer.outputURL)
                }
            }
        }
        
        // Escribir el buffer si es posible
        if let writer = currentWriter,
           writer.status == .writing,
           let input = writer.inputs.first,
           input.isReadyForMoreMediaData {
            
            input.append(sampleBuffer)
        }
        
        // Gestionar rotación de archivos temporales
        manageTempFiles(isBackCamera: isBackCamera)
    }
    
    private func manageTempFiles(isBackCamera: Bool) {
        // Mantener solo los archivos necesarios para los últimos 30 segundos
        var files = isBackCamera ? backTempFiles : frontTempFiles
        let maxFiles = 3 // 30 segundos / 10 segundos por archivo
        
        while files.count > maxFiles {
            if let oldFile = files.first {
                try? FileManager.default.removeItem(at: oldFile)
                files.removeFirst()
            }
        }
        
        if isBackCamera {
            backTempFiles = files
        } else {
            frontTempFiles = files
        }
    }
}
