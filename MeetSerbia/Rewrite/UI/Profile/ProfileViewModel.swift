//
//  ProfileViewModel.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 11. 2. 2026..
//

// ProfileViewModel.swift

import SwiftUI
import FirebaseAuth

enum AppLanguage: String {
    case cyrillic = "sr-RS"
    case latin = "sr-Latn"
    case english = "en"
}

@MainActor
class ProfileViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var userName: String = ""
    @Published var profileImage: UIImage?
    @Published var selectedImage: UIImage?
    @Published var currentLanguage: AppLanguage = .cyrillic
    @Published var isLoading = false
    
    var userModel: UserModel?
    
    // MARK: - Private Properties
    private let networking = NetworkService.shared
    private let profileService = ProfileService.shared
    
    // MARK: - Initialization
    init() {
        loadCurrentLanguage()
        observeFavouriteLocationChanges()
    }
    
    // MARK: - Data Loading
    func loadUserData() {
        isLoading = true
        
        Task {
            do {
                let user = try await networking.getUser(id: UserDefaultsManager.userID)
                self.userModel = user
                self.userName = user.username
                
                networking.downloadImage(from: user.profileImageUrl) { [weak self] image, _ in
                    DispatchQueue.main.async {
                        self?.profileImage = image
                    }
                }
                
                isLoading = false
            } catch {
                isLoading = false
            }
        }
    }
    
    // MARK: - Image Upload
    func uploadProfileImage() {
        guard let image = selectedImage else { return }
        
        Task {
            let imageData = image.jpegData(compressionQuality: 0.8) ?? Data()
            let response = try? await networking.uploadImage(imageData: imageData, fileName: "profile")
            
            profileImage = image
            userModel?.profileImageUrl = response?.fileId ?? ""
            
            if let updatedUser = userModel {
                try? await profileService.updateProfile(userId: updatedUser.id, user: updatedUser)
            }
        }
    }
    
    // MARK: - Language
    private func loadCurrentLanguage() {
        let lang = UserDefaultsManager.language
        switch lang {
        case "en":
            currentLanguage = .english
        case "sr-Latn":
            currentLanguage = .latin
        default:
            currentLanguage = .cyrillic
        }
    }
    
    func switchLanguage(_ language: AppLanguage) {
        currentLanguage = language
        UserDefaultsManager.language = language.rawValue
        UserDefaultsManager.setAppLanguage(language.rawValue)
        NotificationCenter.default.post(name: Notification.Name("LocalizationChanged"), object: nil)
    }
    
    // MARK: - Navigation
    
    func openHelpAndSupport() {
        if let url = URL(string: "https://meetserbia.rs/en/support/") {
            UIApplication.shared.open(url)
        }
    }
    
    private func navigateToSplash() {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else { return }
        
        let vc = UIStoryboard(name: "Main", bundle: .main)
            .instantiateViewController(withIdentifier: "splashVC") as! LaunchScreenViewController
        vc.modalPresentationStyle = .fullScreen
        window.rootViewController = vc
        window.makeKeyAndVisible()
    }
    
    // MARK: - Account Actions
    
    func logout() {
        try? Auth.auth().signOut()
        UserDefaultsManager.logedIn = false
        UserDefaultsManager.profileTutorialDone = false
        UserDefaultsManager.mainTutorialDone = false
        
        navigateToSplash()
    }
    
    func deleteAccount() {
        guard let user = Auth.auth().currentUser else { return }
        
        Task {
            do {
                try await profileService.deleteProfile(userId: UserDefaultsManager.userID)
                user.delete { [weak self] error in
                    if error == nil {
                        DispatchQueue.main.async {
                            self?.logout()
                        }
                    }
                }
            } catch {
                // Handle error
            }
        }
    }
    
    // Observe favourite changes
    
    private func observeFavouriteLocationChanges() {
        NotificationCenter.default.addObserver(
            forName: .favouriteLocationsChanged,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let self else { return }
            guard let id = notification.object as? String else { return }

            self.userModel?.savedLocations?.removeAll { $0.id == id }
        }
    }
}
