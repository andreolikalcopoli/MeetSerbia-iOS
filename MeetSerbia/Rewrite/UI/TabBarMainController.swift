//
//  TabBarMainController.swift
//  MeetSerbia
//
//  Created by Andrija Randjelovic on 22.2.26..
//

import UIKit
import SCLAlertView

class TabBarMainController: UITabBarController, UITabBarControllerDelegate {
    
    private var isRegistrationFlow = false
    private let selectionPill = UIView()
    
    // Custom pill only needed pre-iOS 26 (26+ has the system Liquid Glass pill)
    private var usesCustomPill: Bool {
        if #available(iOS 26.0, *) { return false }
        return true
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        delegate = self
        
        setupViewControllers()
        setupTabBarAppearance()
        
        
        if usesCustomPill {
            setupSelectionPill()
        }
        
        selectedIndex = 1
        AppUtility.lockOrientation(.portrait)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        tabBar.layer.cornerRadius = 30
        tabBar.layer.maskedCorners = [
            .layerMinXMinYCorner,
            .layerMaxXMinYCorner
        ]
        tabBar.layer.masksToBounds = true
        
        if usesCustomPill {
            movePill(animated: false)
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if usesCustomPill {
            DispatchQueue.main.async { [weak self] in
                self?.movePill(animated: false)
            }
        }
    }
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        AppUtility.orientationLock
    }
    
    override var shouldAutorotate: Bool {
        true
    }
    
    // MARK: - Setup
    
    private func setupViewControllers() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        
        let travelVC = storyboard.instantiateViewController(
            withIdentifier: "TravelViewController"
        ) as! UINavigationController
        
        let homeVC = storyboard.instantiateViewController(
            withIdentifier: "HomePageViewController"
        ) as! UINavigationController
        
        let profileVC = storyboard.instantiateViewController(
            withIdentifier: "ProfileViewController"
        ) as! UINavigationController
        
        viewControllers = [travelVC, homeVC, profileVC]
    }
    
    private func setupTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .black
        
        let itemAppearance = UITabBarItemAppearance()
        itemAppearance.normal.iconColor = .white
        
        // Pre-26: icon sits on top of our blue pill, keep it white.
        // 26+: icon sits in the system pill, tint it blue for contrast.
        if usesCustomPill {
            itemAppearance.selected.iconColor = .white
        } else {
            itemAppearance.selected.iconColor = Constants.defaultColor
        }
        
        appearance.stackedLayoutAppearance = itemAppearance
        appearance.inlineLayoutAppearance = itemAppearance
        appearance.compactInlineLayoutAppearance = itemAppearance
        
        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
    }
    
    // MARK: - Custom Selection Pill (pre-iOS 26 only)
    
    private func setupSelectionPill() {
        selectionPill.backgroundColor = Constants.defaultColor
        selectionPill.layer.cornerRadius = 19
        selectionPill.isUserInteractionEnabled = false
        selectionPill.isHidden = true          // stay hidden until first valid position
        tabBar.insertSubview(selectionPill, at: 0)
    }

    private func movePill(animated: Bool) {
        let buttons = tabBar.subviews
            .filter { $0.frame.width > 0 && String(describing: type(of: $0)).contains("Button") }
            .sorted { $0.frame.minX < $1.frame.minX }
        
        guard selectedIndex < buttons.count else { return }
        let target = buttons[selectedIndex]
        
        // Bail if layout isn't settled (prevents the corner glitch)
        guard target.frame.width > 1, target.frame.midX > 1 else { return }
        
        let pillSize = CGSize(width: 64, height: 38)
        let frame = CGRect(
            x: target.frame.midX - pillSize.width / 2,
            y: target.frame.midY - pillSize.height / 2,
            width: pillSize.width,
            height: pillSize.height
        )
        
        // First valid placement: position without animation, then reveal
        if selectionPill.isHidden {
            selectionPill.frame = frame
            selectionPill.isHidden = false
            return
        }
        
        UIView.animate(withDuration: animated ? 0.25 : 0) {
            self.selectionPill.frame = frame
        }
    }
    
    // MARK: - UITabBarControllerDelegate
    
    func tabBarController(
        _ tabBarController: UITabBarController,
        shouldSelect viewController: UIViewController
    ) -> Bool {
        if viewController == viewControllers?.last && !isLoggedIn {
            showLoginAlert()
            return false
        }
        
        return true
    }
    
    func tabBarController(
        _ tabBarController: UITabBarController,
        didSelect viewController: UIViewController
    ) {
        if usesCustomPill {
            movePill(animated: true)
        }
    }
    
    // MARK: - Authentication
    
    private var isLoggedIn: Bool {
        Constants().userDefLoginKey == true
    }
    
    private func showLoginAlert() {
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
        ) { [weak self] in
            self?.navigateToAuth(isRegistration: true)
        }
        
        alertView.addButton(
            LocalizationManager.shared.localizeString(localizableString: "used_app"),
            backgroundColor: Constants.defaultColor
        ) { [weak self] in
            self?.navigateToAuth(isRegistration: false)
        }
        
        alertView.showInfo(
            LocalizationManager.shared.localizeString(localizableString: "option_unavailable"),
            subTitle: LocalizationManager.shared.localizeString(localizableString: "to_countinue")
        )
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            alertView.hideView()
        }
    }
    
    private func navigateToAuth(isRegistration: Bool) {
        isRegistrationFlow = isRegistration
        performSegue(withIdentifier: "backToReg", sender: self)
    }
    
    func triggerAuthNavigation(isRegistration: Bool) {
        navigateToAuth(isRegistration: isRegistration)
    }
    
    // MARK: - Navigation
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "backToReg",
           let navController = segue.destination as? UINavigationController,
           let registerVC = navController.viewControllers.first as? RegisterViewController {
            registerVC.regFlag = isRegistrationFlow
        }
    }
}
