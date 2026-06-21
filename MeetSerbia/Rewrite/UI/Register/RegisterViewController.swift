import UIKit
import Firebase
import FirebaseAuth
import FirebaseDatabase
import SCLAlertView

class RegisterViewController: UIViewController, UITextFieldDelegate {

    // MARK: - Outlets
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
    private var isSecure = true
    private var isRegisterMode = false
    private let authService = AuthService.shared
    private let networking = NetworkService.shared
    private let localizationManager = LocalizationManager.shared
    private var loadingView: UIView?
    
    var regFlag: Bool? = false

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        configureUI()
        setupNotifications()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        AppUtility.lockOrientation(.portrait)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        AppUtility.lockOrientation(.all, andRotateTo: .portrait)
    }

    // MARK: - UI Setup
    private func configureUI() {
        self.modalPresentationStyle = .fullScreen
        passwordTextField.isSecureTextEntry = true
        googleButton.isHidden = true
        fbButton.isHidden = true
        self.hidesBottomBarWhenPushed = true

        setupPlaceholders()
        setupTextFieldIcons()
        setupGestureRecognizers()
        setupNavigation()
        updateModeUI()
    }

    private func setupPlaceholders() {
        passwordTextField.placeholder = localizationManager.localizeString(localizableString: "passHint")
        nameTextField.placeholder = localizationManager.localizeString(localizableString: "nameHint")
        emailTextField.placeholder = localizationManager.localizeString(localizableString: "emailHint")
        
        passwordTextField.delegate = self
        nameTextField.delegate = self
        emailTextField.delegate = self
    }

    private func setupTextFieldIcons() {
        nameTextField.setRightIcon(imageName: "checkmark")
        emailTextField.setRightIcon(imageName: "checkmark")
        passwordTextField.setRightIcon(imageName: "eye")
        passwordTextField.rightView?.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(togglePasswordVisibility)))
    }

    private func setupGestureRecognizers() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        registerView.addGestureRecognizer(tapGesture)
        logoImage.addGestureRecognizer(tapGesture)
        logoImage.layer.cornerRadius = 8
        logoImage.isUserInteractionEnabled = true
    }

    private func setupNavigation() {
        let backButton = UIBarButtonItem(title: localizationManager.localizeString(localizableString: "bck"), style: .plain, target: self, action: #selector(backButtonTapped))
        navigationItem.leftBarButtonItem = backButton
    }

    private func updateModeUI() {
        isRegisterMode = regFlag == true
        nameTextField.isHidden = !isRegisterMode
        let titleKey = isRegisterMode ? "register" : "getLogin"
        buttonMainClicked.setCustomFont(title: localizationManager.localizeString(localizableString: titleKey), for: .normal)
        
        resetPassLabel.isHidden = isRegisterMode
        resetPassLabel.setTitle(localizationManager.localizeString(localizableString: "resetPass"), for: .normal)

        if isRegisterMode {
            buttonMainClicked.configuration?.baseBackgroundColor = UIColor(red: 0, green: 192/255.0, blue: 64/255.0, alpha: 1.0)
        }
    }

    private func setupNotifications() {
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow(_:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(_:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    // MARK: - Actions
    @IBAction func buttonClicked(_ sender: UIButton) {
        dismissKeyboard()
        guard let email = emailTextField.text,
              let password = passwordTextField.text,
              let name = nameTextField.text else { return }

        showLoading()

        if isRegisterMode {
            let validation = validateRegistrationData()
            guard validation.isValid else {
                hideLoading()
                showToast(message: validation.errorMessage ?? localizationManager.localizeString(localizableString: "enter_valid_data"))
                return
            }
            tryRegister(email: email, password: password, name: name)
        } else {
            tryLogin(email: email, password: password)
        }
    }

    @IBAction func resetPassTapped(_ sender: UIButton) {
        performSegue(withIdentifier: "toReset", sender: nil)
    }

    @objc func togglePasswordVisibility() {
        isSecure.toggle()
        passwordTextField.isSecureTextEntry = isSecure
        let image = isSecure ? "eye" : "eyeslash"
        passwordTextField.setRightIcon(imageName: image, imageSize: CGSize(width: 30, height: 20))
    }

    @objc func dismissKeyboard() {
        view.endEditing(true)
    }

    @objc func backButtonTapped() {
        self.dismiss(animated: true)
    }

    // MARK: - Keyboard Adjustment
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }

    @objc private func keyboardWillShow(_ notification: Notification) {
        guard ((notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue) != nil else { return }
        
        UIView.animate(withDuration: 0.3) {
            switch UIScreen.main.bounds.height {
            case ..<668:
                self.topCons.constant = -180
            case ..<737:
                self.topCons.constant = -150
            case ..<897:
                self.topCons.constant = -80
            default:
                self.topCons.constant = -60
            }
            self.view.layoutIfNeeded()
        }
    }

    @objc private func keyboardWillHide(_ notification: Notification) {
        UIView.animate(withDuration: 0.3) {
            self.topCons.constant = 80
        }
    }

    // MARK: - Registration & Login
    private func validateRegistrationData() -> (isValid: Bool, errorMessage: String?) {
        if nameTextField.text?.isEmpty ?? true {
            return (false, localizationManager.localizeString(localizableString: "missing_name"))
        }

        if emailTextField.text?.isEmpty ?? true {
            return (false, localizationManager.localizeString(localizableString: "missing_email"))
        }

        if passwordTextField.text?.isEmpty ?? true {
            return (false, localizationManager.localizeString(localizableString: "missing_password"))
        }

        if let password = passwordTextField.text, password.count < 6 {
            return (false, localizationManager.localizeString(localizableString: "short_password"))
        }

        return (true, nil)
    }

    private func tryRegister(email: String, password: String, name: String) {
        authService.registerUser(email: email, password: password, name: name) { [weak self] result in
            guard let self = self else { return }
            self.hideLoading()
            switch result {
            case .success(let user):
                self.handleSuccessfulRegister(user: user, password: password)
            case .failure(let error):
                self.handleAuthError(error)
            }
        }
    }

    private func tryLogin(email: String, password: String) {
        authService.loginUser(email: email, password: password) { [weak self] result in
            guard let self = self else { return }
            self.hideLoading()
            switch result {
            case .success(let tokens):
                self.handleSuccessfulLogin(authTokens: tokens)
            case .failure(let error):
                self.handleAuthError(error)
            }
        }
    }

    private func handleSuccessfulRegister(user: UserModel, password: String) {
        tryLogin(email: user.email, password: password)
    }

    private func handleSuccessfulLogin(authTokens: AuthTokens) {
        LocalManager.shared.getAllLocations { locations in
            UserDefaultsManager.token = authTokens.token
            UserDefaultsManager.logedIn = true
            UserDefaultsManager.userID = authTokens.token.idFromJWT() ?? ""
            UserDefaultsManager.setCachedLocations(locations)
            
            DispatchQueue.main.async {
                guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                      let window = windowScene.windows.first else { return }
                
                let storyboard = UIStoryboard(name: "Main", bundle: nil)
                let mainVC = storyboard.instantiateViewController(withIdentifier: "tab")
                window.rootViewController = mainVC
                window.makeKeyAndVisible()
            }
        }
    }

    private func handleAuthError(_ error: AuthError) {
        DispatchQueue.main.async {
            let message = self.localizationManager.localizeString(localizableString: error.localizedKey)
            self.showToast(message: message)
            
            if case .emailAlreadyExists = error {
                self.showRegAlert(isLogin: false, errorMsg: message)
            }
        }
    }

    private func showRegAlert(isLogin: Bool, errorMsg: String) {
        let appearance = SCLAlertView.SCLAppearance(
            kTitleFont: UIFont(name: "HelveticaNeue", size: 20)!,
            kTextFont: UIFont(name: "HelveticaNeue", size: 14)!,
            kButtonFont: UIFont(name: "HelveticaNeue-Bold", size: 14)!,
            showCloseButton: false,
            circleBackgroundColor: Constants.defaultColor
        )

        let alertView = SCLAlertView(appearance: appearance)

        if isLogin {
            alertView.addButton(localizationManager.localizeString(localizableString: "getLogin"),
                                backgroundColor: Constants.defaultColor,
                                target: self, selector: #selector(log))
        } else {
            alertView.addButton(localizationManager.localizeString(localizableString: "register"),
                                backgroundColor: Constants.defaultColor,
                                target: self, selector: #selector(reg))
        }

        alertView.showInfo(localizationManager.localizeString(localizableString: "warning"), subTitle: errorMsg)

        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            alertView.hideView()
        }
    }

    @objc func reg() {
        isRegisterMode = true
        updateModeUI()
    }

    @objc func log() {
        isRegisterMode = false
        updateModeUI()
    }

    // MARK: - Loading View
    private func showLoading() {
        guard loadingView == nil else { return }

        let overlay = UIView(frame: view.bounds)
        overlay.backgroundColor = UIColor(white: 0, alpha: 0.4)

        let indicator = UIActivityIndicatorView(style: .large)
        indicator.center = overlay.center
        indicator.startAnimating()

        overlay.addSubview(indicator)
        view.addSubview(overlay)

        loadingView = overlay
    }

    private func hideLoading() {
        DispatchQueue.main.async {
            self.loadingView?.removeFromSuperview()
            self.loadingView = nil
        }
    }
}
