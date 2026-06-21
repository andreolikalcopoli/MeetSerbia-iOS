//
//  UIKit.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 3. 4. 2026..
//

import Foundation
import UIKit

extension UIFont {
    static func customFont(size: CGFloat) -> UIFont {
        return UIFont(name: "FiraSans-Medium", size: size) ?? UIFont.systemFont(ofSize: size)
    }
}

extension UIButton {
    func setCustomFont(title: String, for state: UIControl.State, fontSize: CGFloat = 20) {
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont(name: "HelveticaNeue", size: fontSize)!,
            .foregroundColor: UIColor.white
        ]
        
        let attributedTitle = NSAttributedString(string: title, attributes: attributes)
        self.setAttributedTitle(attributedTitle, for: state)
    }
}
extension UISearchBar {
    func setAttributedPlaceholder(_ placeholder: String) {
        if let textField = self.value(forKey: "searchField") as? UITextField {
              // Define the font for the placeholder
              let attributes: [NSAttributedString.Key: Any] = [
                  .font: UIFont(name: "HelveticaNeue", size: 17)!
              ]
              textField.attributedPlaceholder = NSAttributedString(string: placeholder, attributes: attributes)
              
              // Set the font for the text inside the search bar
              textField.font = UIFont(name: "HelveticaNeue", size: 17)
          }
          
        if let searchIconView = self.searchIconView() {
                  searchIconView.translatesAutoresizingMaskIntoConstraints = false
                  searchIconView.widthAnchor.constraint(equalToConstant: 24).isActive = true // Set desired width
                  searchIconView.heightAnchor.constraint(equalToConstant: 24).isActive = true // Set desired height
              }
    }
    private func searchIconView() -> UIImageView? {
           return (self.value(forKey: "searchField") as? UITextField)?
               .leftView as? UIImageView
       }
}

extension UIActivityIndicatorView {
    var imageSize: CGSize {
        let imgView = subviews.first { $0 is UIImageView }
        return imgView?.bounds.size ?? .zero
    }
    
    var radius: CGFloat {
        get {
            imageSize.width * scale / 2.0
        }
        set {
            let w = imageSize.width
            scale = (w == 0.0) ? 0 : newValue * 2.0 / w
        }
    }
    
    var scale: CGFloat {
        get {
            
            transform.a
        }
        set {
            transform = CGAffineTransform(scaleX: newValue, y: newValue);
        }
    }
}

extension UITextView {
    func setHyperlink(text: String, link: String) {
        let attributedString = NSMutableAttributedString(string: text)
        attributedString.addAttribute(.link, value: link, range: NSRange(location: 0, length: text.count))
        self.attributedText = attributedString
        self.isEditable = false
        self.isSelectable = true
        self.dataDetectorTypes = .link
    }
}

extension UILabel {
    func setHyperlink(text: String, link: String) {
        let attributedString = NSMutableAttributedString(string: text)
        let range = NSRange(location: 0, length: text.count)
        attributedString.addAttribute(.link, value: link, range: range)
        self.attributedText = attributedString
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        self.isUserInteractionEnabled = true
        self.addGestureRecognizer(tapGesture)
    }
    
    @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
        if let attributedText = self.attributedText, let link = attributedText.attribute(.link, at: 0, effectiveRange: nil) as? String {
            if let url = URL(string: link) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        }
    }
}

class VerticalAlignedLabel: UILabel {
    override func drawText(in rect: CGRect) {
        var newRect = rect
        switch contentMode {
        case .top:
            newRect.size.height = sizeThatFits(rect.size).height
        case .bottom:
            let height = sizeThatFits(rect.size).height
            newRect.origin.y += rect.size.height - height
            newRect.size.height = height
        default:
            ()
        }
        
        super.drawText(in: newRect)
    }
}

extension UIViewController {
    // This method will notify when keyboard appears/ dissapears
    @objc func keyboardNotifications(notification: NSNotification) {
        
        var txtFieldY : CGFloat = 0.0
        let spaceBetweenTxtFieldAndKeyboard : CGFloat = 5.0 //Specify the space between textfield and keyboard
        
        
        var frame = CGRect(x: 0, y: 0, width: 0, height: 0)
        if let activeTextField = UIResponder.currentFirst() as? UITextField ?? UIResponder.currentFirst() as? UITextView {
            // Here we will get accurate frame of textField which is selected if there are multiple textfields
            frame = self.view.convert(activeTextField.frame, from:activeTextField.superview)
            txtFieldY = frame.origin.y + frame.size.height
        }
        
        if let userInfo = notification.userInfo {
            // here we will get frame of keyBoard (i.e. x, y, width, height)
            let keyBoardFrame = (userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue
            let keyBoardFrameY = keyBoardFrame!.origin.y
            let keyBoardFrameHeight = keyBoardFrame!.size.height
            
            var viewOriginY: CGFloat = 0.0
            //Check keyboards Y position and according to that move view up and down
            if keyBoardFrameY >= UIScreen.main.bounds.size.height {
                viewOriginY = 0.0
            } else {
                // if textfields y is greater than keyboards y then only move View to up
                if txtFieldY >= keyBoardFrameY {
                    
                    viewOriginY = (txtFieldY - keyBoardFrameY) + spaceBetweenTxtFieldAndKeyboard
                    
                    //This condition is just to check viewOriginY should not be greator than keyboard height
                    // if its more than keyboard height then there will be black space on the top of keyboard.
                    if viewOriginY > keyBoardFrameHeight { viewOriginY = keyBoardFrameHeight }
                }
            }
            
            //set the Y position of view
            self.view.frame.origin.y = -viewOriginY
        }
    }
}

extension UIResponder {
    static weak var responder: UIResponder?

    static func currentFirst() -> UIResponder? {
        responder = nil
        UIApplication.shared.sendAction(#selector(trap), to: nil, from: nil, for: nil)
        return responder
    }

    @objc private func trap() {
        UIResponder.responder = self
    }
}

extension UIImage {
    func resized(to size: CGSize) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: size)

        return renderer.image { _ in
            self.draw(in: CGRect(origin: .zero, size: size))
        }
    }
}
