//
//  HourlyForecast.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Foundation

struct HourlyForecast: Codable, Equatable, Identifiable {
    let id = UUID()
    let time: Date
    let temperature: Double
    let feelsLike: Double
    let humidity: Int
    let windSpeed: Double
    let windDirection: Int
    let pressure: Double
    let precipitation: Double
    let condition: WeatherCondition
    let isDay: Bool

    private enum CodingKeys: String, CodingKey {
        case time, temperature, feelsLike, humidity, windSpeed, windDirection, pressure, precipitation, condition, isDay
    }
}
