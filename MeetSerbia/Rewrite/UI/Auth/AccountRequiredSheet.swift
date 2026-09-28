//
//  AccountRequiredSheet.swift
//  mts Meet Serbia
//
//  Bottom sheet shown when an action needs a signed-in user. Replaces the two
//  duplicated SCLAlertView popups that previously lived in NavigationHelper
//  (AuthPromptPresenter) and TabBarMainController.
//
//  Figma: mts Meet Serbia / 10 Account Required Popup (65:75)
//

import SwiftUI
import UIKit

// MARK: - View

struct AccountRequiredSheet: View {
    let onNewUser: () -> Void
    let onExistingUser: () -> Void
    let onClose: () -> Void

    private let localization = LocalizationManager.shared

    private func localized(_ key: String) -> String {
        localization.localizeString(localizableString: key)
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            ScrollView {
                VStack(spacing: 0) {
                    Image("ic_modal_user")
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 26, height: 26)
                        .foregroundStyle(AuthTheme.brandBlue)
                        .frame(width: 64, height: 64)
                        .background(AuthTheme.modalIconBackground)
                        .clipShape(Circle())

                    Text(localized("option_unavailable"))
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundStyle(.black)
                        .padding(.top, 18)

                    Text(localized("to_countinue"))
                        .font(.system(size: 14))
                        .foregroundStyle(AuthTheme.textSecondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(14 * 0.55)
                        .frame(maxWidth: 280)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8)

                    AuthPrimaryButton(title: localized("new_user"), action: onNewUser)
                        .padding(.top, 26)

                    AuthSecondaryButton(title: localized("used_app"), action: onExistingUser)
                        .padding(.top, 10)
                }
                .padding(.horizontal, AuthTheme.screenPadding)
                .padding(.top, 28)
                .padding(.bottom, 16)
                .frame(maxWidth: .infinity)
            }

            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.black)
                    .frame(width: 32, height: 32)
                    .background(Color.white.opacity(0.9))
                    .clipShape(Circle())
            }
            .padding(.top, 17)
            .padding(.trailing, 16)
        }
        .background(Color.white)
    }
}

// MARK: - Presenter

/// Single entry point for the account-required sheet. Both the profile tab gate
/// and the home screen route it through here.
enum AccountRequiredSheetPresenter {

    /// Figma sheet height, measured from the top of the sheet to the screen bottom.
    private static let sheetHeight: CGFloat = 369

    /// - Parameters:
    ///   - onNewUser: Overrides the default navigation for "new user". Pass this
    ///     when the caller reaches auth through its own segue rather than the
    ///     tab bar's `backToReg`.
    ///   - onExistingUser: Same, for the "already using the app" action.
    static func present(
        onNewUser: (() -> Void)? = nil,
        onExistingUser: (() -> Void)? = nil
    ) {
        guard let presenter = NavigationHelper.getTopViewController() else {
            print("⚠️ [AccountRequiredSheetPresenter] No view controller to present from")
            return
        }

        // Presented lazily so the sheet can dismiss itself before navigating.
        var hostingController: UIViewController?

        let dismissThen: (@escaping () -> Void) -> Void = { action in
            hostingController?.dismiss(animated: true, completion: action)
        }

        let sheet = AccountRequiredSheet(
            onNewUser: {
                dismissThen { onNewUser?() ?? navigateToAuth(isRegistration: true) }
            },
            onExistingUser: {
                dismissThen { onExistingUser?() ?? navigateToAuth(isRegistration: false) }
            },
            onClose: { dismissThen {} }
        )

        let controller = UIHostingController(rootView: sheet)
        hostingController = controller
        controller.view.backgroundColor = .white

        if let sheetController = controller.sheetPresentationController {
            sheetController.detents = [
                .custom { context in min(sheetHeight, context.maximumDetentValue) }
            ]
            sheetController.preferredCornerRadius = 28
            sheetController.prefersGrabberVisible = false
        }

        presenter.present(controller, animated: true)
    }

    // MARK: - Navigation

    private static func navigateToAuth(isRegistration: Bool) {
        guard let tabBarController = findTabBarController() else {
            print("⚠️ [AccountRequiredSheetPresenter] Could not locate TabBarMainController")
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
