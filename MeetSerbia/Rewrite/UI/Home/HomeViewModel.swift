//
//  HomeViewModel.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 3. 4. 2026..
//

import SwiftUI

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var allRoutes: [MeetSerbiaRoute] = []
    @Published var displayedRoutes: [MeetSerbiaRoute] = []
    @Published var savedRoutes: [SavedRoute] = []

    @Published var categories: [HomeCategory] = HomeCategoryDataSource.allCategories
    @Published var selectedCategoryId: String = HomeCategoryDataSource.all.id

    @Published var isLoading = false
    @Published var errorMessage: String?

    private let homeService = HomeRepository.shared

    func getMeetSerbiaRoutes() async {
        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {
            let routes = try await homeService.getPredefinedRoutes()

            allRoutes = routes.sorted { $0.priority < $1.priority }
            selectedCategoryId = HomeCategoryDataSource.all.id
            displayedRoutes = allRoutes

        } catch is CancellationError {
            return

        } catch let error as URLError where error.code == .cancelled {
            return

        } catch {
            allRoutes = []
            displayedRoutes = []
            errorMessage = error.localizedDescription
        }
    }

    func selectCategory(_ category: HomeCategory) {
        selectedCategoryId = category.id
        filterRoutes(category.titleEng)
    }

    private func filterRoutes(_ categoryNameEng: String) {
        let normalizedSelected = categoryNameEng.normalizedCategoryName()

        if normalizedSelected == HomeCategoryDataSource.all.titleEng.normalizedCategoryName() {
            displayedRoutes = allRoutes
            return
        }

        displayedRoutes = allRoutes.filter { route in
            route.category.normalizedCategoryName() == normalizedSelected
        }
    }
    
    // MARK: - Saved Routes

    func getSavedRoutes() async {
        do {
            let user = try await NetworkService.shared.getUser(id: UserDefaultsManager.userID)
            let routes = user.savedRoutes ?? []
            savedRoutes = routes
        } catch {
            savedRoutes = []
        }
    }

    func savedRoute(for route: MeetSerbiaRoute) -> SavedRoute? {
        let match = savedRoutes.first { savedRoute in
            savedRoute.id == route.id
        }
        
        return match
    }

    func isRouteSaved(_ route: MeetSerbiaRoute) -> Bool {
        savedRoute(for: route) != nil
    }

    func toggleSavedRoute(_ route: MeetSerbiaRoute) async {
        guard UserDefaultsManager.logedIn else {
            return
        }
        
        if let savedRoute = savedRoute(for: route) {
            do {
                try await NetworkService.shared.removeFavouriteRoute(routeId: savedRoute.id ?? "")
                                
                savedRoutes.removeAll { $0.id == savedRoute.id }
                                
                await getSavedRoutes()
            } catch {
                // NO-OP
            }
        } else {
            let newSavedRoute = route.toSavedRoute()
            
            do {
                try await NetworkService.shared.saveRoute(route: newSavedRoute)
                                
                if !savedRoutes.contains(where: { $0.id == newSavedRoute.id }) {
                    savedRoutes.append(newSavedRoute)
                } else {
                    // NO-OP
                }
                                
                await getSavedRoutes()
            } catch {
                // NO-OP
            }
        }
    }
}
