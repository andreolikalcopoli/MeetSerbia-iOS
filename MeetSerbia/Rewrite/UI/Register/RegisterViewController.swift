import UIKit
import SwiftUI

/// Storyboard shell for the auth flow.
///
/// The screen itself is now SwiftUI (`LoginScreen` / `RegisterScreen`); this
/// controller only hosts it. It stays a storyboard scene because three existing
/// segues still land here and set `regFlag`:
///   - `backToReg` from TabBarMainController
///   - `toRegFromTravel` from TravelViewController
///   - `next` from PickerViewController
///
/// The legacy Interface Builder subviews are discarded at runtime. The outlets
/// and `@IBAction`s below are intentionally kept: the storyboard scene still
/// references them, and removing them would crash on load. They can go once the
/// `reg` scene is cleaned up in Interface Builder.
class RegisterViewController: UIViewController {

    // MARK: - Legacy storyboard connections (unused, kept for IB compatibility)
    @IBOutlet weak var nameTextField: UITextField!
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var googleButton: UIButton!
    @IBOutlet weak var fbButton: UIButton!
    @IBOutlet weak var logoImage: UIImageView!
    @IBOutlet weak var resetPassLabel: UIButton!
    @IBOutlet weak var buttonMainClicked: UIButton!
    @IBOutlet weak var stackBotCons: NSLayoutConstraint!
    @IBOutlet weak var topCons: NSLayoutConstraint!
    @IBOutlet var registerView: UIView!

    // MARK: - Properties

    /// Set by the incoming segue: `true` opens Register, `false` opens Login.
    var regFlag: Bool? = false

    private let localizationManager = LocalizationManager.shared
    private var hostedScreen: UIViewController?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        self.modalPresentationStyle = .fullScreen
        self.hidesBottomBarWhenPushed = true
        view.backgroundColor = .white

        discardLegacyViews()
        setupNavigation()
        showAuthScreen(isRegistration: regFlag == true)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        AppUtility.lockOrientation(.portrait)
    }

    deinit {
        AppUtility.lockOrientation(.all, andRotateTo: .portrait)
    }

    // MARK: - Setup

    /// The storyboard scene still carries the old form; drop it so only the
    /// hosted SwiftUI screen is visible.
    private func discardLegacyViews() {
        view.subviews.forEach { $0.removeFromSuperview() }
    }

    private func setupNavigation() {
        let backButton = UIBarButtonItem(
            title: localizationManager.localizeString(localizableString: "bck"),
            style: .plain,
            target: self,
            action: #selector(backButtonTapped)
        )
        navigationItem.leftBarButtonItem = backButton
    }

    // MARK: - Hosting

    private func showAuthScreen(isRegistration: Bool) {
        let screen: AnyView = isRegistration
            ? AnyView(RegisterScreen(onSignIn: { [weak self] in
                self?.showAuthScreen(isRegistration: false)
            }))
            : AnyView(LoginScreen(
                onForgotPassword: { [weak self] in self?.openPasswordReset() },
                onSignUp: { [weak self] in self?.showAuthScreen(isRegistration: true) }
            ))

        replaceHostedScreen(with: UIHostingController(rootView: screen))
    }

    private func replaceHostedScreen(with controller: UIViewController) {
        if let existing = hostedScreen {
            existing.willMove(toParent: nil)
            existing.view.removeFromSuperview()
            existing.removeFromParent()
        }

        addChild(controller)
        controller.view.translatesAutoresizingMaskIntoConstraints = false
        controller.view.backgroundColor = .white
        view.addSubview(controller.view)

        NSLayoutConstraint.activate([
            controller.view.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            controller.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            controller.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            controller.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])

        controller.didMove(toParent: self)
        hostedScreen = controller
    }

    // MARK: - Navigation

    private func openPasswordReset() {
        performSegue(withIdentifier: "toReset", sender: nil)
    }

    @objc private func backButtonTapped() {
        if let navigationController, navigationController.viewControllers.count > 1 {
            navigationController.popViewController(animated: true)
        } else {
            dismiss(animated: true)
        }
    }

    // MARK: - Legacy storyboard actions (no-ops, kept for IB compatibility)

    @IBAction func buttonClicked(_ sender: UIButton) {}

    @IBAction func resetPassTapped(_ sender: UIButton) {
        openPasswordReset()
    }
}
