//
//  WeatherServiceProtocol.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Foundation

protocol WeatherServiceProtocol {
    var provider: WeatherServiceProvider { get }
    func fetchWeather(for location: String) async throws -> WeatherData
    func searchLocations(query: String) async throws -> [LocationInfo]
}
