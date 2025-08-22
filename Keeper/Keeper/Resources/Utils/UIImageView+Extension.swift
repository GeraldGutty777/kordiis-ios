//
//  UIImageView+Extension.swift
//  Kordiis
//
//  Created by Ignacio Arias on 21/08/2025.
//

import UIKit
import Kingfisher

extension UIImageView {
    func setImageFromURL(_ url: URL, placeholder: UIImage? = nil, profilePlaceholder: Bool = false) {
        let placeholderImage: UIImage? = profilePlaceholder ? #imageLiteral(resourceName: "UserCircle") : placeholder
        self.kf.indicatorType = .activity
        self.kf.setImage(with: url, placeholder: placeholderImage)
    }
    
    func setImageFromURL(_ url:String, placeholder: UIImage? = nil, profilePlaceholder: Bool = false) {
        
        let placeholderImage: UIImage? = profilePlaceholder ? #imageLiteral(resourceName: "user_placeholder") : placeholder
        
        if let URL = URL(string: url), UIApplication.shared.canOpenURL(URL) {
            
            self.kf.setImage(
                with                : URL,
                placeholder         : placeholderImage
            )
        } else if let _image = UIImage(named: url) {
            self.image = _image
        } else {
            self.image = placeholderImage
        }
    }
    
    func setImageFromURLWithRenderingMode(_ url:String, placeholder: UIImage? = nil, profilePlaceholder: Bool = false) {
        
        let placeholderImage: UIImage? = profilePlaceholder ? #imageLiteral(resourceName: "user_placeholder") : placeholder
        
        if let URL = URL(string: url), UIApplication.shared.canOpenURL(URL) {
            
            self.kf.setImage(
                with                : URL,
                placeholder         : placeholderImage,
                completionHandler:  { [weak self] result in
                    switch result {
                    case .success(let image):
                        self?.image = image.image.withRenderingMode(.alwaysTemplate)
                    case .failure:
                        self?.image = placeholder
                    }
                })
        } else if let _image = UIImage(named: url) {
            self.image = _image
        } else {
            self.image = placeholderImage
        }
    }
    
    func loadImageWithBase64String(imageView: UIImageView, base64String: String) {
        let imageDataPrefix = "data:image/jpeg;base64," // Adjust MIME type if using PNG
        let formattedBase64String = imageDataPrefix + base64String
        
        if let url = URL(string: formattedBase64String) {
            imageView.kf.setImage(with: url)
        }
    }
    
    func loadImageWithBase64String(base64String: String) {
        guard let imageData = Data(base64Encoded: base64String, options: .ignoreUnknownCharacters),
              let image = UIImage(data: imageData) else {
            print("Failed to decode Base64 string")
            return
        }
        self.image = image
    }
    
    func cancelDownload() {
        kf.cancelDownloadTask()
    }
}
