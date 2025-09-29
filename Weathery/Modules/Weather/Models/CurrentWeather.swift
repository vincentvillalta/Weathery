//
//  CurrentWeather.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Foundation

struct CurrentWeather: Codable, Equatable {
    let temperature: Double
    let feelsLike: Double
    let humidity: Int
    let pressure: Double
    let windSpeed: Double
    let windDirection: Int
    let visibility: Double
    let uvIndex: Double
    let condition: WeatherCondition
    let isDay: Bool

    init(temperature: Double, feelsLike: Double, humidity: Int, pressure: Double, windSpeed: Double, windDirection: Int, visibility: Double, uvIndex: Double, condition: WeatherCondition, isDay: Bool) {
        self.temperature = temperature
        self.feelsLike = feelsLike
        self.humidity = humidity
        self.pressure = pressure
        self.windSpeed = windSpeed
        self.windDirection = windDirection
        self.visibility = visibility
        self.uvIndex = uvIndex
        self.condition = condition
        self.isDay = isDay
    }
}
