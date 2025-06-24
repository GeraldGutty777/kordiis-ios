//
//  UIView+Extensions.swift
//  Keeper
//
//  Created by Matias Castillo on 25/01/2025.
//

import UIKit

extension UIView {
    
    func addSubviews(_ views: [UIView]) {
        views.forEach {
            self.addSubview($0)
        }
    }
    
}

extension UIStackView {
    
    func addArrangeSubviews(_ views: [UIView]) {
        views.forEach {
            self.addArrangedSubview($0)
        }
    }
    
}

class GradientCircleView: UIView {

    private let circleView = RadialGradient1View()
    private let circleSize: CGFloat = 200

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }

    private func setupView() {
        backgroundColor = UIColor.black.withAlphaComponent(0.8)

        // Configurar el círculo
        circleView.translatesAutoresizingMaskIntoConstraints = false
        circleView.layer.cornerRadius = circleSize / 2 // Radio del círculo
        circleView.clipsToBounds = true
        addSubview(circleView)

        // Constraints: 20px desde el borde superior e izquierdo
        NSLayoutConstraint.activate([
            circleView.topAnchor.constraint(equalTo: self.topAnchor, constant: 0),
            circleView.leadingAnchor.constraint(equalTo: self.leadingAnchor, constant: 20),
            circleView.widthAnchor.constraint(equalToConstant: circleSize), // Diámetro
            circleView.heightAnchor.constraint(equalToConstant: circleSize)
        ])

    }
}

class GradientCircle2View: UIView {

    private let circleView = RadialGradient2View()
    private let circleSize: CGFloat = 200

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }

    private func setupView() {
        backgroundColor = UIColor.black.withAlphaComponent(0.8)

        // Configurar el círculo
        circleView.translatesAutoresizingMaskIntoConstraints = false
        circleView.layer.cornerRadius = circleSize / 2 // Radio del círculo
        circleView.clipsToBounds = true
        addSubview(circleView)

        // Constraints: 20px desde el borde superior e izquierdo
        NSLayoutConstraint.activate([
            circleView.topAnchor.constraint(equalTo: self.topAnchor, constant: 0),
            circleView.leadingAnchor.constraint(equalTo: self.leadingAnchor, constant: 20),
            circleView.widthAnchor.constraint(equalToConstant: circleSize), // Diámetro
            circleView.heightAnchor.constraint(equalToConstant: circleSize)
        ])

    }
}

class GradientCircle3View: UIView {

    private let circleView = RadialGradient3View()
    private let circleSize: CGFloat = 200

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }

    private func setupView() {
        backgroundColor = UIColor.black.withAlphaComponent(0.8)

        // Configurar el círculo
        circleView.translatesAutoresizingMaskIntoConstraints = false
        circleView.layer.cornerRadius = circleSize / 2 // Radio del círculo
        circleView.clipsToBounds = true
        addSubview(circleView)

        // Constraints: 20px desde el borde superior e izquierdo
        NSLayoutConstraint.activate([
            circleView.topAnchor.constraint(equalTo: self.topAnchor, constant: 0),
            circleView.leadingAnchor.constraint(equalTo: self.leadingAnchor, constant: 20),
            circleView.widthAnchor.constraint(equalToConstant: circleSize), // Diámetro
            circleView.heightAnchor.constraint(equalToConstant: circleSize)
        ])

    }
}

class RadialGradient1View: UIView {

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        backgroundColor = .clear
    }

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }

        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let radius = max(bounds.width, bounds.height) / 2

        // Colores: centro naranja con alpha 0.6 → exterior transparente
        let startColor = UIColor(hexString: "#E09109", alpha: 0.6).cgColor
        let endColor = UIColor(hexString: "#E09109", alpha: 0.0).cgColor

        guard let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                        colors: [startColor, endColor] as CFArray,
                                        locations: [0, 1]) else { return }

        // Dibujar el gradiente radial
        context.drawRadialGradient(gradient,
                                   startCenter: center,
                                   startRadius: 0,
                                   endCenter: center,
                                   endRadius: radius,
                                   options: [.drawsAfterEndLocation])
    }
}

class RadialGradient2View: UIView {

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        backgroundColor = .clear
    }

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }

        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let radius = max(bounds.width, bounds.height) / 2

        // Colores: centro naranja con alpha 0.6 → exterior transparente
        let startColor = UIColor(hexString: "#EC11BC", alpha: 0.6).cgColor
        let endColor = UIColor(hexString: "#EC11BC", alpha: 0.0).cgColor

        guard let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                        colors: [startColor, endColor] as CFArray,
                                        locations: [0, 1]) else { return }

        // Dibujar el gradiente radial
        context.drawRadialGradient(gradient,
                                   startCenter: center,
                                   startRadius: 0,
                                   endCenter: center,
                                   endRadius: radius,
                                   options: [.drawsAfterEndLocation])
    }
}

class RadialGradient3View: UIView {

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        backgroundColor = .clear
    }

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }

        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let radius = max(bounds.width, bounds.height) / 2

        // Colores: centro naranja con alpha 0.6 → exterior transparente
        let startColor = UIColor(hexString: "#5BAD88", alpha: 0.6).cgColor
        let endColor = UIColor(hexString: "#5BAD88", alpha: 0.0).cgColor

        guard let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                        colors: [startColor, endColor] as CFArray,
                                        locations: [0, 1]) else { return }

        // Dibujar el gradiente radial
        context.drawRadialGradient(gradient,
                                   startCenter: center,
                                   startRadius: 0,
                                   endCenter: center,
                                   endRadius: radius,
                                   options: [.drawsAfterEndLocation])
    }
}

class BlurView: UIView {

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }

    private func setupView() {
//        let blurEffect = UIBlurEffect(style: UIBlurEffect.Style.systemUltraThinMaterialDark)
        let blurEffect = UIBlurEffect(style: UIBlurEffect.Style.dark)
        let blurEffectView = UIVisualEffectView(effect: blurEffect)
        blurEffectView.frame = bounds
        blurEffectView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(blurEffectView)
        alpha = 0.8
    }
}
