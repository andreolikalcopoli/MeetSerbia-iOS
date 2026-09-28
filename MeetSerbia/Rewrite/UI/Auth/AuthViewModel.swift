//
//  AuthViewModel.swift
//  mts Meet Serbia
//
//  Backs LoginScreen and RegisterScreen. Wraps AuthService and owns the
//  post-login session write + root swap, which previously lived inside
//  RegisterViewController.
//

import SwiftUI
import UIKit

@MainActor
final class AuthViewModel: ObservableObject {

    // MARK: - Form state

    @Published var name = ""
    @Published var email = ""
    @Published var password = ""
    @Published var confirmPassword = ""

    // MARK: - UI state

    /// Driven through a window-level overlay so the navigation bar and its back
    /// button are covered too.
    @Published var isLoading = false {
        didSet {
            guard isLoading != oldValue else { return }
            isLoading ? AuthLoadingOverlayPresenter.show() : AuthLoadingOverlayPresenter.hide()
        }
    }

    @Published var errorMessage: String?

    private let authService: AuthService
    private let localization = LocalizationManager.shared

    init(authService: AuthService = .shared) {
        self.authService = authService
    }

    private func localized(_ key: String) -> String {
        localization.localizeString(localizableString: key)
    }

    // MARK: - Login

    func login() {
        guard validateLogin() else { return }

        isLoading = true
        authService.loginUser(email: email.trimmed, password: password) { [weak self] result in
            Task { @MainActor in
                guard let self else { return }
                switch result {
                case .success(let tokens):
                    self.completeLogin(with: tokens)
                case .failure(let error):
                    self.isLoading = false
                    self.errorMessage = self.localized(error.localizedKey)
                }
            }
        }
    }

    // MARK: - Register

    func register() {
        guard validateRegistration() else { return }

        isLoading = true
        let password = self.password
        authService.registerUser(email: email.trimmed, password: password, name: name.trimmed) { [weak self] result in
            Task { @MainActor in
                guard let self else { return }
                switch result {
                case .success:
                    // Registration only creates the account; log in to obtain tokens.
                    self.authService.loginUser(email: self.email.trimmed, password: password) { loginResult in
                        Task { @MainActor in
                            switch loginResult {
                            case .success(let tokens):
                                self.completeLogin(with: tokens)
                            case .failure(let error):
                                self.isLoading = false
                                self.errorMessage = self.localized(error.localizedKey)
                            }
                        }
                    }
                case .failure(let error):
                    self.isLoading = false
                    self.errorMessage = self.localized(error.localizedKey)
                }
            }
        }
    }

    // MARK: - Validation

    private func validateLogin() -> Bool {
        if email.trimmed.isEmpty {
            errorMessage = localized("missing_email")
            return false
        }

        if password.isEmpty {
            errorMessage = localized("missing_password")
            return false
        }

        if password.count < 6 {
            errorMessage = localized("short_password")
            return false
        }

        return true
    }

    private func validateRegistration() -> Bool {
        if name.trimmed.isEmpty {
            errorMessage = localized("missing_name")
            return false
        }

        if email.trimmed.isEmpty {
            errorMessage = localized("missing_email")
            return false
        }

        if password.isEmpty {
            errorMessage = localized("missing_password")
            return false
        }

        if password.count < 6 {
            errorMessage = localized("short_password")
            return false
        }

        if password != confirmPassword {
            errorMessage = localized("passwords_mismatch")
            return false
        }

        return true
    }

    // MARK: - Session

    /// Mirrors the previous RegisterViewController.handleSuccessfulLogin: cache
    /// locations, persist the session, then swap the window root to the tab bar.
    private func completeLogin(with tokens: AuthTokens) {
        LocalManager.shared.getAllLocations { locations in
            UserDefaultsManager.token = tokens.token
            UserDefaultsManager.logedIn = true
            UserDefaultsManager.userID = tokens.token.idFromJWT() ?? ""
            UserDefaultsManager.setCachedLocations(locations)

            Task { @MainActor in
                self.isLoading = false
                Self.swapRootToTabBar()
            }
        }
    }

    private static func swapRootToTabBar() {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else { return }

        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let mainVC = storyboard.instantiateViewController(withIdentifier: "tab")
        window.rootViewController = mainVC
        window.makeKeyAndVisible()
    }
}

private extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}
