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

import SCLAlertView

struct AuthPromptPresenter {
    static func showLoginRequired() {
        let appearance = SCLAlertView.SCLAppearance(
            kTitleFont: UIFont(name: "HelveticaNeue", size: 20)!,
            kTextFont: UIFont(name: "HelveticaNeue", size: 14)!,
            kButtonFont: UIFont(name: "HelveticaNeue-Bold", size: 14)!,
            showCloseButton: false,
            showCircularIcon: false,
            shouldAutoDismiss: true,
            circleBackgroundColor: Constants.defaultColor
        )

        let alertView = SCLAlertView(appearance: appearance)

        alertView.addButton(
            LocalizationManager.shared.localizeString(localizableString: "new_user"),
            backgroundColor: Constants.greenColor
        ) {
            navigateToAuth(isRegistration: true)
        }

        alertView.addButton(
            LocalizationManager.shared.localizeString(localizableString: "used_app"),
            backgroundColor: Constants.defaultColor
        ) {
            navigateToAuth(isRegistration: false)
        }

        alertView.showInfo(
            LocalizationManager.shared.localizeString(localizableString: "option_unavailable"),
            subTitle: LocalizationManager.shared.localizeString(localizableString: "to_countinue")
        )

        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            alertView.hideView()
        }
    }

    private static func navigateToAuth(isRegistration: Bool) {
        guard let tabBarController = findTabBarController() else {
            print("⚠️ [AuthPromptPresenter] Could not locate TabBarMainController")
            return
        }
        tabBarController.triggerAuthNavigation(isRegistration: isRegistration)
    }

    private static func findTabBarController() -> TabBarMainController? {
        guard let root = UIApplication.shared.connectedScenes
            .compactMap({ ($0 as? UIWindowScene)?.keyWindow?.rootViewController })
            .first else { return nil }

        return findTabBarController(in: root)
    }

    private static func findTabBarController(in vc: UIViewController) -> TabBarMainController? {
        if let tabBar = vc as? TabBarMainController {
            return tabBar
        }
        if let nav = vc as? UINavigationController {
            for child in nav.viewControllers {
                if let found = findTabBarController(in: child) { return found }
            }
        }
        if let presented = vc.presentedViewController {
            if let found = findTabBarController(in: presented) { return found }
        }
        for child in vc.children {
            if let found = findTabBarController(in: child) { return found }
        }
        return nil
    }
}
