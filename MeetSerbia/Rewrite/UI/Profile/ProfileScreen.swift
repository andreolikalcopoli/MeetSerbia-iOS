//
//  ProfileScreen.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 11. 2. 2026..
//

// ProfileScreen.swift

import SwiftUI

// MARK: - Profile Screen

struct ProfileScreen: View {
    @StateObject private var viewModel = ProfileViewModel()
    @State private var isLanguageExpanded = false
    @State private var showImagePicker = false
    @State private var showLogoutAlert = false
    @State private var showDeleteConfirmation = false
    @State private var showSavedRoutes = false
    @State private var showSavedLocations = false
    
    private let localizationManager = LocalizationManager.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(localizationManager.localizeString(localizableString: "profileTitle"))                .font(.title)
                .fontWeight(.bold)
                .padding(.horizontal)
            
            // Profile Card
            ProfileCard(
                name: viewModel.userName,
                image: viewModel.profileImage,
                onImageTap: { showImagePicker = true }
            )
            
            // Menu Items
            VStack(spacing: 12) {
//                ProfileMenuItem(icon: "bell", title: localizationManager.localizeString(localizableString: "notifications")) {
//                }
                
                ProfileMenuItem(icon: "heart", title: localizationManager.localizeString(localizableString: "savedLocations")) {
                    showSavedLocations = true
                }
                
                ProfileMenuItem(icon: "map", title: localizationManager.localizeString(localizableString: "savedRoutes")) {
                    showSavedRoutes = true
                }
                
                // Language (expandable)
                LanguageMenuItem(
                    isExpanded: $isLanguageExpanded,
                    selectedLanguage: viewModel.currentLanguage,
                    onLanguageSelect: { language in
                        viewModel.switchLanguage(language)
                    }
                )
                
//                ProfileMenuItem(icon: "gearshape", title: localizationManager.localizeString(localizableString: "settings")) {}
                
                ProfileMenuItem(icon: "questionmark.circle", title: localizationManager.localizeString(localizableString: "helpSupport")) {
                    viewModel.openHelpAndSupport()
                }
            }
            
            // Logout Button
            LogoutButton {
                showLogoutAlert = true
            }
            
            Spacer()
        }
        .padding(.top)
        .background(Color(.systemBackground))
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(image: $viewModel.selectedImage, onImagePicked: {
                viewModel.uploadProfileImage()
            })
        }
        .alert(localizationManager.localizeString(localizableString: "accountControl"), isPresented: $showLogoutAlert) {
            Button(localizationManager.localizeString(localizableString: "logout"), role: .none) {
                viewModel.logout()
            }
            Button(localizationManager.localizeString(localizableString: "deleteAccount"), role: .destructive) {
                showDeleteConfirmation = true
            }
            Button(localizationManager.localizeString(localizableString: "cancel"), role: .cancel) {}
        } message: {
            Text(localizationManager.localizeString(localizableString: "whatWouldYouLikeToDo"))
        }
        .alert(localizationManager.localizeString(localizableString: "areYouSure"), isPresented: $showDeleteConfirmation) {
            Button("OK", role: .destructive) {
                viewModel.deleteAccount()
            }
            Button(localizationManager.localizeString(localizableString: "cancel"), role: .cancel) {}
        } message: {
            Text(localizationManager.localizeString(localizableString: "deleteCannotBeUndone"))
        }
        .fullScreenCover(isPresented: $showSavedRoutes, onDismiss: {
            viewModel.loadUserData()
        }) {
            FavouriteRoutesScreen(
                viewModel: FavouriteRoutesViewModel(
                    routes: viewModel.userModel?.savedRoutes ?? []
                )
            )
        }
        .fullScreenCover(isPresented: $showSavedLocations, onDismiss: {
            viewModel.loadUserData()
        }) {
            FavouriteLocationsScreen(
                viewModel: FavouriteLocationsViewModel(
                    locations: Utils().transformSavedLocationsToLocalities(viewModel.userModel?.savedLocations)
                )
            )
        }
        .onAppear {
            viewModel.loadUserData()
        }
    }
}

// MARK: - Profile Card

struct ProfileCard: View {
    let name: String
    let image: UIImage?
    let onImageTap: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            Button(action: onImageTap) {
                if let image = image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 60, height: 60)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.white, lineWidth: 1))
                } else {
                    Image(systemName: "person.crop.circle.fill")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 60, height: 60)
                        .foregroundColor(.gray)
                }
            }
            
            Text(name)
                .font(.title3)
                .fontWeight(.semibold)
            
            Spacer()
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
        .padding(.horizontal)
    }
}

// MARK: - Profile Menu Item

struct ProfileMenuItem: View {
    let icon: String
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .frame(width: 24)
                
                Text(title)
                    .font(.body)
                
                Spacer()
                
                Image(systemName: "chevron.down")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .foregroundColor(.primary)
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(16)
        }
        .padding(.horizontal)
    }
}

// MARK: - Language Menu Item

struct LanguageMenuItem: View {
    @Binding var isExpanded: Bool
    let selectedLanguage: AppLanguage
    let onLanguageSelect: (AppLanguage) -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            Button(action: {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isExpanded.toggle()
                }
            }) {
                HStack {
                    Image(systemName: "character.book.closed")
                        .font(.title3)
                        .frame(width: 24)
                    
                    Text(LocalizationManager.shared.localizeString(localizableString: "language"))
                        .font(.body)
                    
                    Spacer()
                    
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .foregroundColor(.primary)
                .padding()
            }
            
            if isExpanded {
                VStack(spacing: 8) {
                    LanguageOption(
                        title: "Ћирилица",
                        imageName: "cyr",
                        isSelected: selectedLanguage == .cyrillic,
                        action: { onLanguageSelect(.cyrillic) }
                    )
                    LanguageOption(
                        title: "Latinica",
                        imageName: "srb 1",
                        isSelected: selectedLanguage == .latin,
                        action: { onLanguageSelect(.latin) }
                    )
                    LanguageOption(
                        title: "English",
                        imageName: "eng",
                        isSelected: selectedLanguage == .english,
                        action: { onLanguageSelect(.english) }
                    )
                }
                .padding(.horizontal)
                .padding(.bottom, 12)
            }
        }
        .background(Color(.systemGray6))
        .cornerRadius(16)
        .padding(.horizontal)
    }
}

struct LanguageOption: View {
    let title: String
    let imageName: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .clipShape(Circle())
                
                Text(title)
                    .font(.subheadline)
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundColor(.blue)
                }
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 12)
            .background(isSelected ? Color.blue.opacity(0.1) : Color.clear)
            .cornerRadius(8)
        }
        .foregroundColor(.primary)
        .opacity(isSelected ? 1.0 : 0.7)
    }
}

// MARK: - Logout Button

struct LogoutButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: "slider.horizontal.3")
                Text(LocalizationManager.shared.localizeString(localizableString: "accountControl"))
                    .fontWeight(.medium)
            }
            .foregroundColor(.red)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.red.opacity(0.1))
            .cornerRadius(16)
        }
        .padding(.horizontal)
    }
}

// MARK: - Preview

#Preview {
    ProfileScreen()
}
