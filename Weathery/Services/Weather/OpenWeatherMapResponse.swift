//
//  OpenWeatherMapResponse.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Foundation

struct OpenWeatherMapResponse: Codable {
    let coord: Coordinates
    let weather: [WeatherInfo]
    let main: MainWeatherData
    let visibility: Int?
    let wind: WindData?
    let sys: SystemData
    let name: String

    struct Coordinates: Codable {
        let lon: Double
        let lat: Double
    }

    struct WeatherInfo: Codable {
        let id: Int
        let main: String
        let description: String
        let icon: String
    }

    struct MainWeatherData: Codable {
        let temp: Double
        let feels_like: Double
        let pressure: Double
        let humidity: Int
    }

    struct WindData: Codable {
        let speed: Double
        let deg: Int
    }

    struct SystemData: Codable {
        let country: String
        let sunrise: Int
        let sunset: Int
    }
}

struct OpenWeatherMapLocationResponse: Codable {
    let name: String
    let country: String
    let state: String?
    let lat: Double
    let lon: Double
}
