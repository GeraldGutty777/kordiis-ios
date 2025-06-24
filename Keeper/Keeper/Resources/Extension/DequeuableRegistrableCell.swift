//
//  DequeuableRegistrableCell.swift
//  Keeper
//
//  Created by Ignacio Arias on 11/06/2025.
//

import UIKit

protocol Identificable   { static var  identifier: String { get } }
protocol NibInstanciable { static func nib() -> UINib }

extension UICollectionViewCell : Identificable, NibInstanciable {}
extension UITableViewCell      : Identificable, NibInstanciable {}
extension UITableViewHeaderFooterView {
    static var identifier: String { return String.init(describing: Self.self) }
}
extension Identificable {
    static var identifier: String { return String.init(describing: Self.self) }
}

extension NibInstanciable where Self: Identificable {
    
    static func nib() -> UINib {
        return UINib(nibName: identifier, bundle: nil)
    }
}

extension UICollectionView {
    
    func register<T:UICollectionViewCell>(cellType:T.Type)  {

        self.register(cellType.nib(), forCellWithReuseIdentifier: cellType.identifier)
    }
    
    func dequeue<T:UICollectionViewCell>(cellType:T.Type, at indexPath:IndexPath) -> T {
        return self.dequeueReusableCell(withReuseIdentifier: cellType.identifier, for: indexPath) as! T
    }
    
    func configure(delegate: UICollectionViewDelegateFlowLayout? = nil, dataSource: UICollectionViewDataSource? = nil, cells: [UICollectionViewCell.Type], contentInset: UIEdgeInsets = .zero) {
        self.delegate = delegate
        self.dataSource = dataSource
        self.contentInset = contentInset
        
        for cell in cells {
            let nib = UINib(nibName: String(describing: cell.self), bundle: nil)
            self.register(nib, forCellWithReuseIdentifier: String(describing: cell.self))
        }
    }
    
    func setEmptyMessage(condition: Bool = true, message: String, image: UIImage? = nil) {
        guard condition else {
            backgroundView = nil
            return
        }
        
        let containerView = UIView(frame: CGRect(x: 0, y: 0, width: bounds.size.width, height: bounds.size.height))
        
        let imageView = UIImageView(frame: .init(x: 0, y: 0, width: 125, height: 125))
        imageView.contentMode = .scaleAspectFit
        imageView.image = image
        imageView.isHidden = image == nil
        
        let messageLabel = UILabel(frame: .zero)
        messageLabel.text = message
        messageLabel.textColor = .darkGray
        messageLabel.numberOfLines = 0
        messageLabel.textAlignment = .center
//        messageLabel.font = UIFont.Poppins.regular(withSize: 16)
        messageLabel.sizeToFit()
        
        let stack = UIStackView(frame: .zero)
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 12
        
        stack.addArrangedSubview(imageView)
        stack.addArrangedSubview(messageLabel)
        
        containerView.addSubview(stack)
        
        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            stack.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            stack.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16)
        ])
        
        backgroundView = containerView
    }

    func restore() {
        self.backgroundView = nil
    }
}

extension UITableView {
    
    func register<T:UITableViewCell>(cellType:T.Type)  {
        self.register(cellType.nib(), forCellReuseIdentifier: cellType.identifier)
    }
    
    public func registerFromClass<T: UITableViewHeaderFooterView>(headerFooterView: T.Type) {
        register(T.self, forHeaderFooterViewReuseIdentifier: "\(T.self)")
        
    }
    
    func dequeue<T:UITableViewCell>(cellType:T.Type) -> T {
        return self.dequeueReusableCell(withIdentifier: cellType.identifier) as! T
    }
    
    func dequeue<T:UITableViewHeaderFooterView>(headerType:T.Type) -> T {
        return self.dequeueReusableHeaderFooterView(withIdentifier: headerType.identifier) as! T
    }
    
    func configure(delegate: UITableViewDelegate? = nil, dataSource: UITableViewDataSource? = nil, cells: [UITableViewCell.Type], showIndicators: Bool = false, refreshControlTarget: NSObject? = nil, refreshControlAction: Selector? = nil, withSeparator: Bool? = nil) {
        self.delegate = delegate
        self.dataSource = dataSource
        
        for cell in cells {
            let nib = UINib(nibName: String(describing: cell.self), bundle: nil)
            self.register(nib, forCellReuseIdentifier: String(describing: cell.self))
        }
        
        self.showsVerticalScrollIndicator   = showIndicators
        self.showsHorizontalScrollIndicator = showIndicators
        self.separatorStyle                 = .none
        if let withSeparator = withSeparator, withSeparator {
            self.separatorStyle = .singleLine
        }
        self.contentInsetAdjustmentBehavior = .never
        
        if let target = refreshControlTarget,
           let action = refreshControlAction {
            let refreshControl = UIRefreshControl()
            refreshControl.addTarget(target, action: action, for: .valueChanged)
            self.refreshControl = refreshControl
        }
    }
    
    func setEmptyMessage(condition: Bool = true, message: String?, image: UIImage? = nil) {
        guard condition else {
            backgroundView = nil
            return
        }
        
        let containerView = UIView(frame: CGRect(x: 0, y: 0, width: bounds.size.width, height: bounds.size.height))
        
        let imageView = UIImageView(frame: .init(x: 0, y: 0, width: 125, height: 125))
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .darkGray
        imageView.image = image
        imageView.isHidden = image == nil
        
        let messageLabel = UILabel(frame: .zero)
        messageLabel.text = message
        messageLabel.textColor = .darkGray
        messageLabel.numberOfLines = 0
        messageLabel.textAlignment = .center
//        messageLabel.font = UIFont.Poppins.regular(withSize: 16)
        messageLabel.sizeToFit()
        
        let stack = UIStackView(frame: .zero)
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 12
        
        stack.addArrangedSubview(imageView)
        stack.addArrangedSubview(messageLabel)
        
        containerView.addSubview(stack)
        
        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            stack.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            stack.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            
            imageView.heightAnchor.constraint(equalToConstant: 125),
            imageView.widthAnchor.constraint(equalToConstant: 125)
        ])
        
        backgroundView = containerView
    }

    func restore() {
        self.backgroundView = nil
    }
    
}
