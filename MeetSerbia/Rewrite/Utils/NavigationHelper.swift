//
//  NavigationHelper.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 21. 2. 2026..
//
import SwiftUI
import Foundation
import UIKit

struct NavigationHelper {
    static func getTopNavigationController() -> UINavigationController? {
        guard let windowScene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first,
              let keyWindow = windowScene.windows.first(where: { $0.isKeyWindow }),
              let rootVC = keyWindow.rootViewController else {
            print("NavigationHelper: Could not find key window or root view controller")
            return nil
        }

        let topVC = topViewController(from: rootVC)

        if let nav = topVC as? UINavigationController {
            return nav
        }

        if let nav = topVC.navigationController {
            return nav
        }

        print("NavigationHelper: No navigation controller found. Top VC = \(type(of: topVC))")
        return nil
    }

    private static func topViewController(from controller: UIViewController) -> UIViewController {
        if let nav = controller as? UINavigationController {
            return topViewController(from: nav.visibleViewController ?? nav)
        }

        if let tab = controller as? UITabBarController {
            return topViewController(from: tab.selectedViewController ?? tab)
        }

        if let presented = controller.presentedViewController {
            return topViewController(from: presented)
        }

        for child in controller.children.reversed() {
            return topViewController(from: child)
        }

        return controller
    }

    static func push<Content: View>(
        _ view: Content,
        animated: Bool = true,
        hidesBottomBar: Bool = true
    ) {
        guard let navController = getTopNavigationController() else { return }

        let hostingController = UIHostingController(rootView: view)
        hostingController.hidesBottomBarWhenPushed = hidesBottomBar
        navController.pushViewController(hostingController, animated: animated)
    }
    
    static func push<T: UIViewController>(
        storyboard: String = "Main",
        identifier: String,
        type: T.Type,
        animated: Bool = true,
        hidesBottomBar: Bool = true,
        configure: ((T) -> Void)? = nil
    ) {
        let storyboard = UIStoryboard(name: storyboard, bundle: nil)
        guard let vc = storyboard.instantiateViewController(withIdentifier: identifier) as? T else {
            print("❌ Failed to instantiate \(identifier)")
            return
        }

        configure?(vc)
        pushViewController(vc, animated: animated, hidesBottomBar: hidesBottomBar)
    }

    static func present<Content: View>(
        _ view: Content,
        animated: Bool = true,
        fullScreen: Bool = false
    ) {
        guard let navController = getTopNavigationController() else { return }

        let hostingController = UIHostingController(rootView: view)
        if fullScreen {
            hostingController.modalPresentationStyle = .fullScreen
        }

        navController.present(hostingController, animated: animated)
    }

    static func pushViewController(
        _ viewController: UIViewController,
        animated: Bool = true,
        hidesBottomBar: Bool = true
    ) {
        guard let navController = getTopNavigationController() else { return }

        viewController.hidesBottomBarWhenPushed = hidesBottomBar
        navController.pushViewController(viewController, animated: animated)
    }

    static func presentViewController(
        _ viewController: UIViewController,
        animated: Bool = true,
        fullScreen: Bool = false
    ) {
        guard let navController = getTopNavigationController() else { return }

        if fullScreen {
            viewController.modalPresentationStyle = .fullScreen
        }

        navController.present(viewController, animated: animated)
    }
    
    static func presentFromTopViewController(
        _ viewController: UIViewController,
        animated: Bool = true,
        fullScreen: Bool = false
    ) {
        guard let topVC = getTopViewController() else { return }

        if fullScreen {
            viewController.modalPresentationStyle = .fullScreen
        }

        topVC.present(viewController, animated: animated)
    }
    
    static func getTopViewController() -> UIViewController? {
        guard let windowScene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first,
              let keyWindow = windowScene.windows.first(where: { $0.isKeyWindow }),
              let rootVC = keyWindow.rootViewController else {
            print("NavigationHelper: Could not find key window or root view controller")
            return nil
        }

        return topViewController(from: rootVC)
    }
}

/// Thin façade kept for existing call sites. The account-required prompt is now
/// the `AccountRequiredSheet` bottom sheet (Figma 65:75); the two duplicated
/// SCLAlertView copies that used to live here and in TabBarMainController are gone.
struct AuthPromptPresenter {
    static func showLoginRequired() {
        AccountRequiredSheetPresenter.present()
    }
}
