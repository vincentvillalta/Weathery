//
//  ForecastDay.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Foundation

struct ForecastDay: Codable, Equatable, Identifiable {
    let id = UUID()
    let date: Date
    let maxTemperature: Double
    let minTemperature: Double
    let avgTemperature: Double
    let maxWind: Double
    let totalPrecipitation: Double
    let avgHumidity: Int
    let condition: WeatherCondition
    let uvIndex: Double
    let hours: [HourlyForecast]?

    private enum CodingKeys: String, CodingKey {
        case date, maxTemperature, minTemperature, avgTemperature, maxWind, totalPrecipitation, avgHumidity, condition, uvIndex, hours
    }
}
