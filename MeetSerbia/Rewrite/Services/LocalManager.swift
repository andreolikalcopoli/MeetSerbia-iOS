//
//  LocalManager.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 21.5.25..
//

import Foundation

final class LocalManager {
    static let shared = LocalManager()

    private let networking = NetworkService.shared
    private(set) var allLocations: [Locality] = []
    private(set) var allTolls: [Toll] = []

    private init() {
        loadCachedData()
    }

    private func loadCachedData() {
        UserDefaultsManager.getCachedLocations { [weak self] locations in
            if let locations = locations {
                self?.allLocations = locations
            }
        }

        UserDefaultsManager.getCachedTolls { [weak self] tolls in
            if let tolls = tolls {
                self?.allTolls = tolls
            }
        }
    }

    func fetchAllData() async {
        await withTaskGroup(of: Void.self) { group in
            group.addTask { await self.fetchLocations() }
            group.addTask { await self.fetchTolls() }
        }
    }

    private func fetchLocations() async {
        do {
            let locations = try await networking.getAllLocalities()
            self.allLocations = locations
            UserDefaultsManager.setCachedLocations(locations)
            print("📍 Loaded \(locations.count) locations")
        } catch {
            print("❌ Failed to fetch locations:", error)
        }
    }

    private func fetchTolls() async {
        do {
            let tolls = try await networking.getTolls()
            self.allTolls = tolls
            UserDefaultsManager.setCachedTolls(tolls)
            print("🚧 Loaded \(tolls.count) tolls")
        } catch {
            print("❌ Failed to fetch tolls:", error)
        }
    }

    // For backward compatibility if some places still use a callback
    func getAllLocations(completion: @escaping ([Locality]) -> Void) {
        if !allLocations.isEmpty {
            completion(allLocations)
        } else {
            Task {
                await fetchLocations()
                completion(allLocations)
            }
        }
    }
}
