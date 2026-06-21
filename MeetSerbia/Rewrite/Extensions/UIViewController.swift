//
//  UIViewController.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 21.5.25..
//

import UIKit

extension UIViewController {
    func showToast(message: String) {
        DispatchQueue.main.async {
            let toastLabel = UILabel(frame: CGRect(x: self.view.frame.size.width/2 - 125, y: self.view.frame.size.height-200, width: 250, height: 35))
            toastLabel.backgroundColor = UIColor.black.withAlphaComponent(0.6)
            toastLabel.textColor = UIColor.white
            toastLabel.font = UIFont.systemFont(ofSize: 12.0)
            toastLabel.textAlignment = .center
            toastLabel.text = message
            toastLabel.alpha = 1.0
            toastLabel.layer.cornerRadius = 10
            toastLabel.clipsToBounds = true
            self.view.addSubview(toastLabel)
            
            UIView.animate(withDuration: 4.0, delay: 0.1, options: .curveEaseOut, animations: {
                toastLabel.alpha = 0.0
            }, completion: { _ in
                toastLabel.removeFromSuperview()
            })
        }
    }
    
    func getTopNavigationController() -> UINavigationController? {
        guard let windowScene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first,
              let rootVC = windowScene.windows.first?.rootViewController else {
            return nil
        }
        
        var topVC = rootVC
        while let presented = topVC.presentedViewController {
            topVC = presented
        }
        
        if let tabBar = topVC as? UITabBarController {
            topVC = tabBar.selectedViewController ?? topVC
        }
        
        return topVC as? UINavigationController ?? topVC.navigationController
    }
    
    func topMostViewController() -> UIViewController {
            if let presented = presentedViewController {
                return presented.topMostViewController()
            }
            if let nav = self as? UINavigationController {
                return nav.visibleViewController?.topMostViewController() ?? nav
            }
            if let tab = self as? UITabBarController {
                return tab.selectedViewController?.topMostViewController() ?? tab
            }
            return self
        }
}
