//
//  LocationSearchService.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Foundation

final class LocationSearchService: LocationSearchServiceProtocol {
    private let networkClient: NetworkClientProtocol

    init(networkClient: NetworkClientProtocol) {
        self.networkClient = networkClient
    }

    func searchLocations(query: String, using provider: WeatherServiceProvider) async throws -> [LocationInfo] {
        let validatedQuery = try LocationValidator.validate(query)

        let weatherService = WeatherServiceFactory.createService(for: provider)
        return try await weatherService.searchLocations(query: validatedQuery)
    }
}
