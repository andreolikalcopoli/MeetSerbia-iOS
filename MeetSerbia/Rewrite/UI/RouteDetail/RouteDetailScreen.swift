//
//  RouteDetailScreen.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 11. 2. 2026..
//

import SwiftUI

// MARK: - Route Detail Screen

struct RouteDetailScreen: View {
    let route: MeetSerbiaRoute
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            ScrollView {
                ZStack(alignment: .bottomLeading) {
                    // Hero Image
                    RemoteImageView(imagePath: route.imageUrl.codeImagePath())
                        .frame(minWidth: 0, maxWidth: .infinity)
                    
                    // Gradient overlay
                    LinearGradient(
                        colors: [.clear, .black.opacity(0.7), .black],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    
                    // Content
                    VStack(alignment: .leading, spacing: 16) {
                        Spacer()
                        
                        Text(route.title)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        HStack(spacing: 4) {
                            Image(systemName: "mappin.circle")
                                .foregroundColor(.white)
                            Text(route.location)
                                .foregroundColor(.white)
                        }
                        .font(.subheadline)
                        
                        RouteDescriptionView(
                            description: route.routeDescription.htmlToAttributedStringSwiftUI,
                            duration: route.duration,
                            highlights: route.highlights.htmlToAttributedStringSwiftUI,
                            recommended: route.recommended.htmlToAttributedStringSwiftUI
                        )
                        
                        HStack {
                            Spacer()
                            StartRouteButton {
                                openTravelScreen()
                            }
                        }
                        .padding(.top, 8)
                    }
                    .padding(20)
                    .padding(.bottom, 20)
                }
                .frame(minHeight: UIScreen.main.bounds.height)
            }

            // Back button
            Button {
                if let nav = NavigationHelper.getTopNavigationController() {
                    nav.popViewController(animated: true)
                }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .background(
                        Circle()
                            .fill(Color.black.opacity(0.4))
                    )
            }
            .padding(.leading, 16)
            .padding(.top, 36)
        }
        .background(Color.black)
        .ignoresSafeArea()
    }
    
    private func openTravelScreen() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let vc = storyboard.instantiateViewController(withIdentifier: "TravelVC") as? TravelViewController else {
            print("failed to instantiate TravelVC")
            return
        }

        vc.routeFromDetails = route
        if let nav = NavigationHelper.getTopNavigationController() {
            nav.pushViewController(vc, animated: true)
        }
    }
}

// MARK: - Route Description View

struct RouteDescriptionView: View {
    let description: AttributedString
    let duration: String
    let highlights: AttributedString
    let recommended: AttributedString
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(description)
                .foregroundColor(.white.opacity(0.9))
            
            Text(LocalizationManager.shared.localizeString(localizableString: "durationLabel")).foregroundColor(.blue).fontWeight(.bold) +
            Text(duration).foregroundColor(.white)
            
            Text(LocalizationManager.shared.localizeString(localizableString: "highlightsLabel")).foregroundColor(.blue).fontWeight(.bold) +
            Text(highlights).foregroundColor(.white)
            
            Text(LocalizationManager.shared.localizeString(localizableString: "recommendedLabel")).foregroundColor(.blue).fontWeight(.bold) +
            Text(recommended).foregroundColor(.white)
        }
        .font(.body)
    }
}

// MARK: - Start Route Button

struct StartRouteButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(LocalizationManager.shared.localizeString(localizableString: "startRouteCaps"))
                    .fontWeight(.semibold)
                Image(systemName: "play.fill")
            }
            .foregroundColor(.white)
            .padding(.horizontal, 32)
            .padding(.vertical, 16)
            .background(Color.blue)
            .cornerRadius(28)
        }
    }
}

// MARK: - Preview

#Preview {
    RouteDetailScreen(route: MeetSerbiaRoute())
}
