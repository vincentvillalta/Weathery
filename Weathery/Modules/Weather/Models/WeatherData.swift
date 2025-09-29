//
//  WeatherData.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//


import Foundation

struct WeatherData: Codable, Equatable {
    let location: LocationInfo
    let current: CurrentWeather
    let forecast: [ForecastDay]?
    let lastUpdated: Date
    let source: WeatherServiceProvider

    init(location: LocationInfo, current: CurrentWeather, forecast: [ForecastDay]? = nil, source: WeatherServiceProvider) {
        self.location = location
        self.current = current
        self.forecast = forecast
        self.lastUpdated = Date()
        self.source = source
    }
}
