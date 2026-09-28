//
//  LoginScreen.swift
//  mts Meet Serbia
//
//  Figma: mts Meet Serbia / 8 Login (65:17)
//

import SwiftUI

struct LoginScreen: View {
    /// Opens the existing password reset flow.
    var onForgotPassword: () -> Void = {}
    /// Switches to the register screen.
    var onSignUp: () -> Void = {}

    @StateObject private var viewModel = AuthViewModel()

    private let localization = LocalizationManager.shared

    private func localized(_ key: String) -> String {
        localization.localizeString(localizableString: key)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                AuthBrandHeader()
                    .padding(.top, 24)

                AuthTitleBlock(
                    title: localized("login_title"),
                    subtitle: localized("login_subtitle")
                )
                .padding(.top, 24)

                AuthTextField(
                    label: localized("emailHint"),
                    placeholder: "you@example.com",
                    text: $viewModel.email,
                    keyboardType: .emailAddress,
                    textContentType: .emailAddress
                )
                .padding(.top, 22)

                AuthTextField(
                    label: localized("passHint"),
                    placeholder: localized("login_password_hint"),
                    text: $viewModel.password,
                    isSecure: true,
                    textContentType: .password,
                    submitLabel: .done
                )
                .padding(.top, 12)

                Button(action: onForgotPassword) {
                    Text(localized("login_forgot_password"))
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(AuthTheme.brandBlue)
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.top, 10)

                AuthPrimaryButton(
                    title: localized("login_sign_in"),
                    isEnabled: !viewModel.isLoading,
                    action: viewModel.login
                )
                .padding(.top, 20)

                AuthSwitchLine(
                    question: localized("login_no_account"),
                    actionTitle: localized("login_sign_up"),
                    action: onSignUp
                )
                .padding(.top, 18)
            }
            .padding(.horizontal, AuthTheme.screenPadding)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Color.white)
        .alert(
            localized("warning"),
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )
        ) {
            Button(localized("ok"), role: .cancel) { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
}
