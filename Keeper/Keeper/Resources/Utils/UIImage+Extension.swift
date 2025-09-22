//
//  UIImage+Extension.swift
//  Kordiis
//
//  Created by Ignacio Arias on 04/09/2025.
//

import UIKit

extension UIImage {
    func convertImageToBase64String() -> String? {
        guard let imageData = self.jpegData(compressionQuality: 0.8) else { return nil }
        let base64String = imageData.base64EncodedString(options: [])
        return "data:image/png;base64,\(base64String)"
    }
}
