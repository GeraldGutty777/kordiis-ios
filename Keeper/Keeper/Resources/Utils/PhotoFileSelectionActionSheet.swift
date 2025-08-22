//
//  PhotoPick.swift
//  Kordiis
//
//  Created by Ignacio Arias on 21/08/2025.
//


import UIKit
import MobileCoreServices
import Photos

protocol PhotoPickerDelegate: UIImagePickerControllerDelegate, UINavigationControllerDelegate {}

protocol PhotoFileSelectionActionSheetDelegate: AnyObject {
    func imageSelected(image: UIImage?)
}

typealias PhotoFileSelectionActionSheetImageSelectedBlock = (UIImage?) -> ()

class PhotoFileSelectionActionSheet : NSObject, UIActionSheetDelegate {
    
    weak var viewController: UIViewController?
    
    weak var pickerDelegate: PhotoFileSelectionActionSheetDelegate?
    private var onImageSelected: PhotoFileSelectionActionSheetImageSelectedBlock?
    
    var actVC: UIAlertController?
    
    static func show(on viewController: UIViewController, pickerDelegate: PhotoFileSelectionActionSheetDelegate?){
        PhotoFileSelectionActionSheet()
            .configure(viewController: viewController, pickerDelegate: pickerDelegate)
            .selectFile()
    }
    
    static func show(on viewController: UIViewController, onImageSelected: PhotoFileSelectionActionSheetImageSelectedBlock?){
        PhotoFileSelectionActionSheet()
            .configure(viewController: viewController, onImageSelected: onImageSelected)
            .selectFile()
    }

    func configure(viewController: UIViewController, pickerDelegate: PhotoFileSelectionActionSheetDelegate?) -> PhotoFileSelectionActionSheet {
        
        self.viewController = viewController
        self.pickerDelegate = pickerDelegate
        
        return self
    }
    
    func configure(viewController: UIViewController, onImageSelected: PhotoFileSelectionActionSheetImageSelectedBlock?) -> PhotoFileSelectionActionSheet {
        
        self.viewController = viewController
        self.onImageSelected = onImageSelected
        
        return self
    }
    
    func selectFile() {
        self.actVC = UIAlertController(title: "PHOTOS_GALLERY_ADD_PHOTO".localized, message: nil, preferredStyle: .actionSheet)
        let takePhotoAc = UIAlertAction (title: "PHOTOS_GALLERY_TAKE_PHOTO".localized, style: .default) { (action) in
            self.takePhotoFromCamera()
        }
        let selectVC = UIAlertAction (title: "PHOTOS_GALLERY_SELECT_PHOTO".localized, style: .default) { (action) in
            self.takePhotoFromGallery()
        }
        let cancelButton = UIAlertAction (title: "ACCOUNT_EDIT_CANCEL_BUTTON_TITLE".localized, style: .cancel, handler: nil)
        actVC?.addAction(takePhotoAc)
        actVC?.addAction(selectVC)
        actVC?.addAction(cancelButton)
        
        self.viewController?.present(actVC!, animated: true, completion: nil)
    }
    
    private func takePhotoFromCamera() {
        if (UIImagePickerController.isSourceTypeAvailable(UIImagePickerController.SourceType.camera)) {
            
            let picker = UIImagePickerController()
            picker.delegate = self
            picker.mediaTypes = [String(kUTTypeImage)]
            picker.sourceType = .camera
            picker.cameraDevice = .rear
            picker.allowsEditing = true
            
            viewController?.present(picker, animated: true, completion: nil)
        }
    }
    
    private func takePhotoFromGallery(){
        if (UIImagePickerController.isSourceTypeAvailable(UIImagePickerController.SourceType.photoLibrary)) {
            let picker = UIImagePickerController()
            picker.delegate = self
            picker.mediaTypes = [String(kUTTypeImage)]
            picker.sourceType = UIImagePickerController.SourceType.photoLibrary
            picker.allowsEditing = true
            
            viewController?.present(picker, animated: true, completion: nil)
        }
    }
    
    func dismissPicker(picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
        self.actVC = nil
    }
}

extension PhotoFileSelectionActionSheet : PhotoPickerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        // Local variable inserted by Swift 4.2 migrator.
        let info = convertFromUIImagePickerControllerInfoKeyDictionary(info)
        
        var image = info[convertFromUIImagePickerControllerInfoKey(UIImagePickerController.InfoKey.editedImage)] as? UIImage
        if image == nil {
            image = info[convertFromUIImagePickerControllerInfoKey(UIImagePickerController.InfoKey.originalImage)] as? UIImage
        }
        
        self.pickerDelegate?.imageSelected(image: image)
        self.onImageSelected?(image)
        self.dismissPicker(picker: picker)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        self.dismissPicker(picker: picker)
    }
}

final class PickPhotoController: NSObject {
    weak var viewController: UIViewController?
    private var onImageSelected: PhotoFileSelectionActionSheetImageSelectedBlock?
    
    var mode: UIImagePickerController.SourceType?
    
    init(viewController:UIViewController?) {
        self.viewController = viewController
    }
    required init?(coder aDecoder: NSCoder) {
        fatalError()
    }
    
    func withMode(_ mode: UIImagePickerController.SourceType?) -> PickPhotoController {
        self.mode = mode
        return self
    }
    
    private func dismissPicker(picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
    }
    
    func start(onImageSelected: PhotoFileSelectionActionSheetImageSelectedBlock?) {
        self.onImageSelected = onImageSelected
        switch mode {
        case .camera?:
            takePhotoFromCamera()
        case .photoLibrary?:
            takePhotoFromGallery()
        case .savedPhotosAlbum?:
            takePhotoFromGallery()
        default:
            break
        }
    }
    
    private func takePhotoFromCamera() {
        if (UIImagePickerController.isSourceTypeAvailable(UIImagePickerController.SourceType.camera)) {
            
            let picker = UIImagePickerController()
            picker.delegate = self
            picker.mediaTypes = [String(kUTTypeImage)]
            picker.sourceType = .camera
            picker.cameraDevice = .rear
            picker.allowsEditing = false
            
            viewController?.present(picker, animated: true, completion: nil)
        }
    }
    
    private func takePhotoFromGallery(){
        if (UIImagePickerController.isSourceTypeAvailable(UIImagePickerController.SourceType.photoLibrary)) {
            let picker = UIImagePickerController()
            picker.delegate = self
            picker.mediaTypes = [String(kUTTypeImage)]
            picker.sourceType = UIImagePickerController.SourceType.photoLibrary
            picker.allowsEditing = false
            
            viewController?.present(picker, animated: true, completion: nil)
        }
    }
}

extension PickPhotoController : PhotoPickerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        // Local variable inserted by Swift 4.2 migrator.
        let info = convertFromUIImagePickerControllerInfoKeyDictionary(info)
        
        var image = info[convertFromUIImagePickerControllerInfoKey(UIImagePickerController.InfoKey.editedImage)] as? UIImage
        if image == nil {
            image = info[convertFromUIImagePickerControllerInfoKey(UIImagePickerController.InfoKey.originalImage)] as? UIImage
        }
        
        self.onImageSelected?(image)
        self.dismissPicker(picker: picker)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        self.dismissPicker(picker: picker)
    }
}

// Helper function inserted by Swift 4.2 migrator.
fileprivate func convertFromUIImagePickerControllerInfoKeyDictionary(_ input: [UIImagePickerController.InfoKey: Any]) -> [String: Any] {
    return Dictionary(uniqueKeysWithValues: input.map {key, value in (key.rawValue, value)})
}

// Helper function inserted by Swift 4.2 migrator.
fileprivate func convertFromUIImagePickerControllerInfoKey(_ input: UIImagePickerController.InfoKey) -> String {
    return input.rawValue
}
