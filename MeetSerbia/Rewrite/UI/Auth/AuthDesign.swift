//
//  AuthDesign.swift
//  mts Meet Serbia
//
//  Design tokens and shared building blocks for the auth screens.
//  Figma: mts Meet Serbia / 8 Login (65:17), 9 Register (65:46),
//         10 Account Required Popup (65:75).
//
//  Values are kept in sync with the Android app's colors.xml so the two
//  platforms stay identical.
//

import SwiftUI
import UIKit

// MARK: - Loading overlay

/// Adds the dimmed spinner to the *window*, not to the screen's own view.
///
/// The auth screens sit inside a UINavigationController, so an overlay hosted in
/// the view controller's view is drawn underneath the navigation bar and leaves
/// the back button exposed. Attaching to the window covers the bar too.
enum AuthLoadingOverlayPresenter {
    private static var overlay: UIView?

    static func show() {
        guard overlay == nil, let window = keyWindow else { return }

        let dimmingView = UIView(frame: window.bounds)
        dimmingView.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        dimmingView.autoresizingMask = [.flexibleWidth, .flexibleHeight]

        let spinner = UIActivityIndicatorView(style: .large)
        spinner.color = .white
        spinner.translatesAutoresizingMaskIntoConstraints = false
        spinner.startAnimating()
        dimmingView.addSubview(spinner)

        NSLayoutConstraint.activate([
            spinner.centerXAnchor.constraint(equalTo: dimmingView.centerXAnchor),
            spinner.centerYAnchor.constraint(equalTo: dimmingView.centerYAnchor),
        ])

        window.addSubview(dimmingView)
        overlay = dimmingView
    }

    static func hide() {
        overlay?.removeFromSuperview()
        overlay = nil
    }

    private static var keyWindow: UIWindow? {
        let windows = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)

        return windows.first(where: \.isKeyWindow) ?? windows.first
    }
}

// MARK: - Tokens

enum AuthTheme {
    /// Android: @color/lightBlue
    static let brandBlue = Color(red: 78 / 255, green: 133 / 255, blue: 235 / 255)
    /// Android: @color/text_secondary
    static let textSecondary = Color(red: 100 / 255, green: 101 / 255, blue: 101 / 255)
    /// Android: @color/field_background
    static let fieldBackground = Color(red: 243 / 255, green: 244 / 255, blue: 246 / 255)
    /// Android: @color/modal_icon_background
    static let modalIconBackground = Color(red: 234 / 255, green: 241 / 255, blue: 255 / 255)

    static let screenPadding: CGFloat = 24
    static let fieldHeight: CGFloat = 47
    static let fieldCornerRadius: CGFloat = 16
}

// MARK: - Brand header

/// Circular logo + "MTS / Meet Serbia" wordmark.
struct AuthBrandHeader: View {
    var body: some View {
        HStack(spacing: 12) {
            Image("new_logo")
                .resizable()
                .scaledToFill()
                .frame(width: 38, height: 38)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 0) {
                Text("mts")
                    .font(.system(size: 11, weight: .semibold))
                    .tracking(0.88)
                    .foregroundStyle(AuthTheme.brandBlue)

                Text("Meet Serbia")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.black)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Title block

struct AuthTitleBlock: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 26, weight: .semibold))
                .foregroundStyle(.black)

            Text(subtitle)
                .font(.system(size: 14))
                .foregroundStyle(AuthTheme.textSecondary)
                .lineSpacing(14 * 0.5)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Text field

/// Label above a flat rounded field, matching the Figma "Input Field" component.
struct AuthTextField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    var isSecure = false
    var keyboardType: UIKeyboardType = .default
    var textContentType: UITextContentType?
    var submitLabel: SubmitLabel = .next

    @State private var isRevealed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(AuthTheme.textSecondary)

            HStack(spacing: 8) {
                field
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.black)
                    .keyboardType(keyboardType)
                    .textContentType(textContentType)
                    .textInputAutocapitalization(isSecure || keyboardType == .emailAddress ? .never : .words)
                    .autocorrectionDisabled()
                    .submitLabel(submitLabel)

                if isSecure {
                    Button {
                        isRevealed.toggle()
                    } label: {
                        Image(systemName: isRevealed ? "eye.slash" : "eye")
                            .font(.system(size: 15))
                            .foregroundStyle(AuthTheme.textSecondary)
                    }
                    .accessibilityLabel(isRevealed ? "Hide password" : "Show password")
                }
            }
            .padding(.horizontal, 14)
            .frame(height: AuthTheme.fieldHeight)
            .background(AuthTheme.fieldBackground)
            .clipShape(RoundedRectangle(cornerRadius: AuthTheme.fieldCornerRadius, style: .continuous))
        }
    }

    @ViewBuilder
    private var field: some View {
        if isSecure && !isRevealed {
            SecureField("", text: $text, prompt: promptText)
        } else {
            TextField("", text: $text, prompt: promptText)
        }
    }

    private var promptText: Text {
        Text(placeholder)
            .font(.system(size: 14, weight: .medium))
            .foregroundColor(.black.opacity(0.4))
    }
}

// MARK: - Buttons

struct AuthPrimaryButton: View {
    let title: String
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(AuthTheme.brandBlue)
                .clipShape(Capsule())
                .shadow(color: AuthTheme.brandBlue.opacity(0.28), radius: 10, x: 0, y: 8)
        }
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.6)
    }
}

struct AuthSecondaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(AuthTheme.fieldBackground)
                .clipShape(Capsule())
        }
    }
}

// MARK: - Switch line

/// "Don't have an account? Sign up" — grey question plus a blue action.
struct AuthSwitchLine: View {
    let question: String
    let actionTitle: String
    let action: () -> Void

    var body: some View {
        HStack(spacing: 4) {
            Text(question)
                .font(.system(size: 13))
                .foregroundStyle(AuthTheme.textSecondary)

            Button(action: action) {
                Text(actionTitle)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(AuthTheme.brandBlue)
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }
}
