//
//  LocationSearchServiceProtocol.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Foundation

protocol LocationSearchServiceProtocol {
    func searchLocations(query: String, using provider: WeatherServiceProvider) async throws -> [LocationInfo]
}
