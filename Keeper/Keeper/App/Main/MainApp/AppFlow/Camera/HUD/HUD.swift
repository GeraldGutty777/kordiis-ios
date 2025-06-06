//
//  HUD.swift
//  Keeper
//
//  Created by Ignacio Arias on 02/06/2025.
//

import UIKit

class HUD {
    private static var hudWindow: UIWindow?
    private static var hudView: UIView?

    /// Muestra un overlay semi-transparente con un activity indicator en el centro.
    static func show() {
        DispatchQueue.main.async {
            // Si ya existe, no recrear
            guard hudWindow == nil, hudView == nil else { return }

            // 1) Crear una ventana dedicada sobre la interfaz
            let window = UIWindow(frame: UIScreen.main.bounds)
            window.backgroundColor = .clear
            window.windowLevel = .alert + 1
            window.isHidden = false

            // 2) Crear la vista overlay gris transparente
            let overlay = UIView(frame: window.bounds)
            overlay.backgroundColor = UIColor(white: 0, alpha: 0.5)
            overlay.isUserInteractionEnabled = true

            // 3) Crear el activity indicator (UIActivityIndicatorView)
            let indicator = UIActivityIndicatorView(style: .large)
            indicator.color = .white
            indicator.translatesAutoresizingMaskIntoConstraints = false
            indicator.startAnimating()

            // 4) Agregar el indicador a la vista overlay, centrarlo
            overlay.addSubview(indicator)
            NSLayoutConstraint.activate([
                indicator.centerXAnchor.constraint(equalTo: overlay.centerXAnchor),
                indicator.centerYAnchor.constraint(equalTo: overlay.centerYAnchor)
            ])

            // 5) Establecer la ventana y la vista como propiedades estáticas
            window.addSubview(overlay)
            hudWindow = window
            hudView = overlay
        }
    }

    /// Oculta y elimina el HUD si está presente.
    static func dismiss() {
        DispatchQueue.main.async {
            guard let window = hudWindow, let overlay = hudView else { return }

            // Animar opacidad a 0 y luego limpiar
            UIView.animate(withDuration: 0.2, animations: {
                overlay.alpha = 0
            }, completion: { _ in
                overlay.removeFromSuperview()
                window.isHidden = true
                hudView = nil
                hudWindow = nil
            })
        }
    }
}
