//
//  VideoSavedViewController.swift
//  Kordiis
//
//  Created by Ignacio Arias on 04/07/2025.
//

import UIKit
import Foundation
import CommonCrypto

class VideoSavedViewController: BaseViewController {

    @IBOutlet weak var backgroundBottomView: UIView!
    
    private let urlSaved: [URL]

    var updateCurrentLive: (() -> Void)?

    init(urls: [URL]) {
        urlSaved = urls
        super.init(nibName: nil, bundle: nil)
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        backgroundBottomView.addLightBlurStyle()

        getTokenApi()
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        updateCurrentLive?()
    }

    private func getTokenApi() {
        APIClient.Google.GetToken()
            .dispatch { result in
                switch result {
                case .success(let success):
                    guard let token = success.token else { return }
                    guard let decrytedGoogleToken = AESDecryptor.decryptGoogleToken(token: token) else { return }
                    print(decrytedGoogleToken)
                    self.uploadVideo(token: decrytedGoogleToken)
                case .failure(let failure):
                    print(failure.localizedDescription)
                }
            }
    }

    private func uploadVideo(token: String) {
        upload(token: token) { result in
            switch result {
            case .success(let uploadURL):
                print("Subida inicial creada. Usá esta URL para subir el video:", uploadURL)
                // Aquí deberías hacer el PUT con el archivo binario del video
//                guard let urlBack = self.urlSaved.first else { return }
//                self.uploadVideoFile(fileURL: urlBack, uploadURL: uploadURL, token: token) { result in
//                    switch result {
//                    case .success:
//                        print("✅ Video subido exitosamente.")
//                    case .failure(let error):
//                        print("❌ Error al subir video:", error.localizedDescription)
//                    }
//                }

                // acoplar consecutivamente 2 videos

                guard let urlFront = self.urlSaved.last else { return }
                self.uploadVideoFile(fileURL: urlFront, uploadURL: uploadURL, token: token) { result in
                    switch result {
                    case .success:
                        print("✅ Video subido exitosamente.")
                    case .failure(let error):
                        print("❌ Error al subir video:", error.localizedDescription)
                    }
                }
            case .failure(let error):
                print("Error al iniciar subida:", error)
            }
        }
    }

    func upload(token: String, completion: @escaping (Result<URL, Error>) -> Void) {
        guard let url = URL(string: "https://www.googleapis.com/upload/youtube/v3/videos?uploadType=resumable&part=snippet,status") else {
            completion(.failure(NSError(domain: "URL inválida", code: -1)))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        let body: [String: Any] = [
            "snippet": [
                "title": "My Large Video 4",
                "description": "This is a large video file 4",
                "categoryId": "22"
            ],
            "status": [
                "privacyStatus": "private"
            ]
        ]

        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body, options: [])
        } catch {
            completion(.failure(error))
            return
        }

        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 || httpResponse.statusCode == 201,
                  let location = httpResponse.value(forHTTPHeaderField: "Location"),
                  let uploadURL = URL(string: location) else {
                completion(.failure(NSError(domain: "No se pudo obtener URL de subida", code: -2)))
                return
            }

            completion(.success(uploadURL))
        }

        task.resume()
    }

    func uploadVideoFile(fileURL: URL, uploadURL: URL, token: String, contentType: String = "video/mp4", completion: @escaping (Result<Void, Error>) -> Void) {
        guard let fileData = try? Data(contentsOf: fileURL) else {
            completion(.failure(NSError(domain: "No se pudo cargar el archivo", code: -1)))
            return
        }

        var request = URLRequest(url: uploadURL)
        request.httpMethod = "PUT"
        request.httpBody = fileData
        request.addValue(contentType, forHTTPHeaderField: "Content-Type")
        request.addValue("\(fileData.count)", forHTTPHeaderField: "Content-Length")
        request.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        let task = URLSession.shared.uploadTask(with: request, from: fileData) { _, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            if let httpResponse = response as? HTTPURLResponse {
                if httpResponse.statusCode == 200 || httpResponse.statusCode == 201 {
                    completion(.success(()))
                } else {
                    let err = NSError(
                        domain: "UploadError",
                        code: httpResponse.statusCode,
                        userInfo: [NSLocalizedDescriptionKey: "Error HTTP \(httpResponse.statusCode)"]
                    )
                    completion(.failure(err))
                }
            } else {
                completion(.failure(NSError(domain: "Sin respuesta HTTP", code: -2)))
            }
        }

        task.resume()
    }

    @IBAction func acceptButtonAction(_ sender: Any) {
        self.dismiss(animated: true)
    }

}

class AESDecryptor {
    
    /// Desencripta un token usando AES-256-CBC
    /// - Parameters:
    ///   - encryptedData: Los datos encriptados (como Data)
    ///   - key: La clave de 32 bytes para AES-256
    ///   - iv: El vector de inicialización de 16 bytes
    /// - Returns: Los datos desencriptados o nil si hay error
    static func decrypt(encryptedData: Data, key: Data, iv: Data) -> Data? {
        // Verificar que la clave tenga 32 bytes (256 bits)
        guard key.count == kCCKeySizeAES256 else {
            print("Error: La clave debe tener 32 bytes para AES-256")
            return nil
        }
        
        // Verificar que el IV tenga 16 bytes
        guard iv.count == kCCBlockSizeAES128 else {
            print("Error: El IV debe tener 16 bytes")
            return nil
        }
        
        let bufferSize = encryptedData.count + kCCBlockSizeAES128
        var buffer = Array<UInt8>(repeating: 0, count: bufferSize)
        var numBytesDecrypted: size_t = 0
        
        let cryptStatus = encryptedData.withUnsafeBytes { encryptedBytes in
            key.withUnsafeBytes { keyBytes in
                iv.withUnsafeBytes { ivBytes in
                    CCCrypt(
                        CCOperation(kCCDecrypt),
                        CCAlgorithm(kCCAlgorithmAES),
                        CCOptions(kCCOptionPKCS7Padding),
                        keyBytes.bindMemory(to: UInt8.self).baseAddress,
                        key.count,
                        ivBytes.bindMemory(to: UInt8.self).baseAddress,
                        encryptedBytes.bindMemory(to: UInt8.self).baseAddress,
                        encryptedData.count,
                        &buffer,
                        bufferSize,
                        &numBytesDecrypted
                    )
                }
            }
        }
        
        guard cryptStatus == kCCSuccess else {
            print("Error en desencriptación: \(cryptStatus)")
            return nil
        }
        
        return Data(bytes: buffer, count: numBytesDecrypted)
    }
    
    /// Desencripta un token desde string base64
    /// - Parameters:
    ///   - encryptedBase64: Token encriptado en base64
    ///   - keyString: Clave como string (se convertirá a Data usando UTF-8)
    ///   - ivString: IV como string (se convertirá a Data usando UTF-8)
    /// - Returns: String desencriptado o nil si hay error
    static func decryptFromBase64(encryptedBase64: String, keyString: String, ivString: String) -> String? {
        guard let encryptedData = Data(base64Encoded: encryptedBase64),
              let keyData = keyString.data(using: .utf8),
              let ivData = ivString.data(using: .utf8) else {
            return nil
        }
        
        guard let decryptedData = decrypt(encryptedData: encryptedData, key: keyData, iv: ivData),
              let decryptedString = String(data: decryptedData, encoding: .utf8) else {
            return nil
        }
        
        return decryptedString
    }
    
    /// Desencripta un token desde string hexadecimal
    /// - Parameters:
    ///   - encryptedHex: Token encriptado en hexadecimal
    ///   - keyHex: Clave en hexadecimal
    ///   - ivHex: IV en hexadecimal
    /// - Returns: String desencriptado o nil si hay error
    static func decryptFromHex(encryptedHex: String, keyHex: String, ivHex: String) -> String? {
        guard let encryptedData = Data(hexString: encryptedHex),
              let keyData = Data(hexString: keyHex),
              let ivData = Data(hexString: ivHex) else {
            return nil
        }
        
        guard let decryptedData = decrypt(encryptedData: encryptedData, key: keyData, iv: ivData),
              let decryptedString = String(data: decryptedData, encoding: .utf8) else {
            return nil
        }
        
        return decryptedString
    }

    static func decryptGoogleToken(token: String) -> String? {
        let parts = token.split(separator: ":")
        let encryptedHex: String = String(parts[1])
        let ivHex: String = String(parts[0])
        let keyHex: String = "01234567890123456789012345678901"

        guard let encryptedData = Data(hexString: encryptedHex),
              let keyData = keyHex.data(using: .utf8),
              let ivData = Data(hexString: ivHex) else {
            return nil
        }
        
        guard let decryptedData = decrypt(encryptedData: encryptedData, key: keyData, iv: ivData),
              let decryptedString = String(data: decryptedData, encoding: .utf8) else {
            return nil
        }
        
        return decryptedString
    }
}

// Extension para convertir string hexadecimal a Data
extension Data {
    init?(hexString: String) {
        let len = hexString.count / 2
        var data = Data(capacity: len)
        var i = hexString.startIndex
        for _ in 0..<len {
            let j = hexString.index(i, offsetBy: 2)
            let bytes = hexString[i..<j]
            if var num = UInt8(bytes, radix: 16) {
                data.append(&num, count: 1)
            } else {
                return nil
            }
            i = j
        }
        self = data
    }
}

// MARK: - Versión más robusta con manejo de errores
enum DecryptionError: Error {
    case invalidKey
    case invalidIV
    case invalidEncryptedData
    case decryptionFailed
    case invalidUTF8
}

extension AESDecryptor {

    static func decryptToken(
        encryptedBase64: String,
        key: String,
        iv: String
    ) throws -> String {
        
        guard let encryptedData = Data(base64Encoded: encryptedBase64) else {
            throw DecryptionError.invalidEncryptedData
        }
        
        guard let keyData = key.data(using: .utf8), keyData.count == 32 else {
            throw DecryptionError.invalidKey
        }
        
        guard let ivData = iv.data(using: .utf8), ivData.count == 16 else {
            throw DecryptionError.invalidIV
        }
        
        guard let decryptedData = decrypt(encryptedData: encryptedData, key: keyData, iv: ivData) else {
            throw DecryptionError.decryptionFailed
        }
        
        guard let decryptedString = String(data: decryptedData, encoding: .utf8) else {
            throw DecryptionError.invalidUTF8
        }
        
        return decryptedString
    }
}
