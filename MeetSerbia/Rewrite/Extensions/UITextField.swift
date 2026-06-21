//
//  UITextField.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 20.5.25..
//
import UIKit

extension UITextField {
    
    /// Adds a custom image icon to the right side of the text field.
    /// - Parameters:
    ///   - imageName: The name of the image in your asset catalog.
    ///   - imageSize: The size of the image (default is 20x20).
    ///   - containerWidth: The width of the right view container (default is 55).
    func setRightIcon(imageName: String, imageSize: CGSize = CGSize(width: 20, height: 20), containerWidth: CGFloat = 55) {
        let imageView = UIImageView(frame: CGRect(origin: CGPoint(x: 10, y: (40 - imageSize.height)/2), size: imageSize))
        imageView.image = UIImage(named: imageName)
        imageView.contentMode = .scaleAspectFit
        
        let container = UIView(frame: CGRect(x: 0, y: 0, width: containerWidth, height: 40))
        container.addSubview(imageView)
        
        self.rightView = container
        self.rightViewMode = .always
        self.tintColor = .lightGray
    }
}
