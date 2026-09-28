//
//  RegisterScreen.swift
//  mts Meet Serbia
//
//  Figma: mts Meet Serbia / 9 Register (65:46)
//

import SwiftUI

struct RegisterScreen: View {
    /// Switches to the login screen.
    var onSignIn: () -> Void = {}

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
                    title: localized("register_title"),
                    subtitle: localized("register_subtitle")
                )
                .padding(.top, 24)

                AuthTextField(
                    label: localized("nameHint"),
                    placeholder: localized("register_name_hint"),
                    text: $viewModel.name,
                    textContentType: .name
                )
                .padding(.top, 22)

                AuthTextField(
                    label: localized("emailHint"),
                    placeholder: "you@example.com",
                    text: $viewModel.email,
                    keyboardType: .emailAddress,
                    textContentType: .emailAddress
                )
                .padding(.top, 12)

                AuthTextField(
                    label: localized("passHint"),
                    placeholder: localized("register_password_hint"),
                    text: $viewModel.password,
                    isSecure: true,
                    textContentType: .newPassword
                )
                .padding(.top, 12)

                AuthTextField(
                    label: localized("register_confirm_password"),
                    placeholder: localized("register_confirm_password_hint"),
                    text: $viewModel.confirmPassword,
                    isSecure: true,
                    textContentType: .newPassword,
                    submitLabel: .done
                )
                .padding(.top, 12)

                legalText
                    .padding(.top, 12)

                AuthPrimaryButton(
                    title: localized("register_cta"),
                    isEnabled: !viewModel.isLoading,
                    action: viewModel.register
                )
                .padding(.top, 16)

                AuthSwitchLine(
                    question: localized("register_have_account"),
                    actionTitle: localized("login_sign_in"),
                    action: onSignIn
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

    // MARK: - Legal line

    /// "By creating an account, you agree to the Terms of Service and Privacy Policy."
    /// Built from the localised template so each language can place the two link
    /// phrases wherever its grammar needs them.
    private var legalText: some View {
        Text(legalAttributedString)
            .font(.system(size: 12))
            .foregroundStyle(AuthTheme.textSecondary)
            .tint(AuthTheme.brandBlue)
            .lineSpacing(12 * 0.5)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var legalAttributedString: AttributedString {
        let terms = localized("register_terms")
        let privacy = localized("register_privacy")
        let sentence = String(format: localized("register_legal"), terms, privacy)

        var attributed = AttributedString(sentence)
        attributed.link(phrase: terms, to: LegalLinks.termsOfService)
        attributed.link(phrase: privacy, to: LegalLinks.privacyPolicy)
        return attributed
    }
}

private enum LegalLinks {
    static let termsOfService = URL(string: "https://meetserbia.rs/en/terms-of-service/")!
    static let privacyPolicy = URL(string: "https://meetserbia.rs/en/privacy-policy/")!
}

private extension AttributedString {
    mutating func link(phrase: String, to url: URL) {
        guard let range = range(of: phrase) else { return }
        self[range].link = url
        self[range].foregroundColor = AuthTheme.brandBlue
        self[range].font = .system(size: 12, weight: .medium)
    }
}
