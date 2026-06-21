//
//  HomeRepository.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 3. 4. 2026..
//

final class HomeRepository {
    static let shared = HomeRepository()
    private let network = NetworkService.shared

    private init() {}
    
    func getPredefinedRoutes() async throws -> [MeetSerbiaRoute] {
        try await network.getPredefinedRoutes()
    }
}
