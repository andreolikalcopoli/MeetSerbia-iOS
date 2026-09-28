import SwiftUI

// MARK: - Home Screen

struct HomeScreen: View {
    @StateObject private var viewModel = HomeViewModel()
    @State private var languageRefreshId = UserDefaultsManager.language
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HeaderView()
                
                ExploreMapButton()
                
                CategoryScrollView(
                    categories: viewModel.categories,
                    selectedCategoryId: $viewModel.selectedCategoryId,
                    onSelect: { category in
                        viewModel.selectCategory(category)
                    }
                )
                
                if viewModel.isLoading {
                    HStack {
                        Spacer()
                        ProgressView()
                        Spacer()
                    }
                    .padding(.top, 40)
                } else if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .padding(.horizontal)
                } else {
                    PopularRoutesSection(
                        routes: viewModel.displayedRoutes,
                        savedRoutes: viewModel.savedRoutes,
                        onToggleFavorite: { route in
                            await viewModel.toggleSavedRoute(route)
                        }
                    )
                }
            }
        }
        .background(Color(.systemBackground))
        .task {
            await viewModel.getMeetSerbiaRoutes()
            await viewModel.getSavedRoutes()
        }
        .navigationBarHidden(true)
        .id(languageRefreshId)
        .onAppear {
            languageRefreshId = UserDefaultsManager.language
        }
    }
}

// MARK: - Header View

struct HeaderView: View {
    var body: some View {
        HStack {
            Image("new_logo")
                .resizable()
                .scaledToFill()
                .frame(width: 50, height: 50)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [.purple, .blue, .green, .yellow],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                )
            
            VStack(alignment: .leading, spacing: 2) {
                Text(LocalizationManager().localizeString(localizableString: "welcomeTo"))
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Text("mts Meet Serbia")
                    .font(.title2)
                    .fontWeight(.bold)
            }
            
            Spacer()
            
            Button(action: {}) {
                Image(systemName: "bell")
                    .font(.title2)
                    .foregroundColor(.primary)
                    .padding(12)
                    .background(
                        Circle()
                            .stroke(Color(.systemGray4), lineWidth: 1)
                    )
            }
        }
        .padding(.horizontal)
    }
}

// MARK: - Explore Map Button

struct ExploreMapButton: View {
    var body: some View {
        Button(action: {}) {
            HStack(spacing: 8) {
                Image(systemName: "square.grid.2x2")
                    .font(.body.weight(.semibold))
                Text(LocalizationManager().localizeString(localizableString: "exploreOnMap"))
                    .font(.subheadline)
                    .fontWeight(.semibold)
            }
            .foregroundColor(.blue)
            .onTapGesture {
                NavigationHelper.push(
                    FilteredMapView(
                        selectedCategories: CategoryData().items.map { $0.categoryLat.lowercased() },
                        isAccessibilityEnabled: false,
                        onSelectLocality: { locality in
                            NavigationHelper.push(
                                storyboard: "Main",
                                identifier: "locationDescVC",
                                type: LocationDescriptionViewController.self
                            ) { vc in
                                vc.id = locality.id
                                vc.long = locality.lon
                                vc.lat = locality.lat
                            }
                        }
                    )
                )
            }
        }
        .padding(.horizontal)
    }
}

// MARK: - Category Scroll View

struct CategoryScrollView: View {
    let categories: [HomeCategory]
    @Binding var selectedCategoryId: String
    let onSelect: (HomeCategory) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(categories) { category in
                    CategoryPill(
                        title: category.title,
                        iconName: category.iconName,
                        isSelected: selectedCategoryId == category.id
                    ) {
                        selectedCategoryId = category.id
                        onSelect(category)
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}

struct CategoryPill: View {
    let title: String
    let iconName: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: iconName == nil ? 0 : 6) {
                if let iconName {
                    Image(iconName)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 16, height: 16)
                }

                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(isSelected ? Color.blue : Color(.systemBackground))
            .foregroundColor(isSelected ? .white : .black)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(Color(.systemGray4), lineWidth: isSelected ? 0 : 1)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Popular Routes Section

struct PopularRoutesSection: View {
    let routes: [MeetSerbiaRoute]
    let savedRoutes: [SavedRoute]
    let onToggleFavorite: (MeetSerbiaRoute) async -> Void
    
    let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(LocalizationManager.shared.localizeString(localizableString: "popularRoutes"))
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
            }
            .padding(.horizontal)
            
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(routes) { route in
                    let isRouteFavorite = savedRoutes.contains { $0.predefinedId == route.id }

                    GeometryReader { geo in
                        RouteCard(
                            route: route,
                            isFavorite: isRouteFavorite,
                            onFavoriteTap: { await onToggleFavorite(route) },
                            onTap: { NavigationHelper.push(RouteDetailScreen(route: route)) }
                        )
                        .frame(width: geo.size.width)
                    }
                    .frame(height: 220) // match your card's total height (image 160 + text block)
                    .id(route.id)
                }
            }
            .frame(maxWidth: UIScreen.main.bounds.width) // FORCE the grid itself to screen width
            .padding(.horizontal, 16)
        }
    }
}

// MARK: - Route Card

struct RouteCard: View {
    let route: MeetSerbiaRoute
    let isFavorite: Bool
    let onFavoriteTap: () async -> Void
    let onTap: () -> Void

    @State private var isUpdatingFavorite = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topTrailing) {
                RemoteImageView(imagePath: route.imageUrl.codeImagePath())
                    .frame(height: 160)

                Button {
                    guard !isUpdatingFavorite else { return }
                    
                    // Gate on auth before doing anything else
                    guard Constants().userDefLoginKey == true else {
                        AuthPromptPresenter.showLoginRequired()
                        return
                    }
                    
                    isUpdatingFavorite = true
                    Task {
                        await onFavoriteTap()
                        isUpdatingFavorite = false
                    }
                } label: {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .foregroundColor(isFavorite ? .red : .gray)
                        .padding(10)
                        .background(Color(.systemBackground))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .disabled(isUpdatingFavorite)
                .contentShape(Circle())
                .padding(8)
            }
            .frame(maxWidth: .infinity)
            .clipped()

            VStack(alignment: .leading, spacing: 4) {
                Text(route.title)
                    .font(.headline)
                    .fontWeight(.bold)
                    .lineLimit(1)
                    .foregroundColor(.white)

                HStack(spacing: 4) {
                    Image(systemName: "mappin")
                        .font(.caption)
                    Text(route.location)
                        .font(.caption)
                }
                .foregroundColor(.white.opacity(0.9))
            }
            .padding(12)
            .frame(height: 56, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.black.opacity(0.6))
        }
        .frame(maxWidth: .infinity)        // 1. lock final width
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .contentShape(Rectangle())          // 2. shape comes AFTER frame is locked
        .onTapGesture { onTap() }           // 3. gesture comes LAST, bound to that exact shape
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
    }
}
// MARK: - Preview

#Preview {
    HomeScreen()
}
