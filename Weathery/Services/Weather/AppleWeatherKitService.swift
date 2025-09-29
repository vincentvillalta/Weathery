//
//  AppleWeatherKitService.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Foundation
import WeatherKit
import CoreLocation

final class AppleWeatherKitService: WeatherServiceProtocol {
    let provider: WeatherServiceProvider = .appleWeatherKit
    private let weatherService = WeatherService.shared
    private let geocodingService: GeocodingServiceProtocol

    init(geocodingService: GeocodingServiceProtocol) {
        self.geocodingService = geocodingService
    }

    func fetchWeather(for location: String) async throws -> WeatherData {
        // First, geocode the location to get coordinates
        let coordinates = try await geocodingService.getCoordinates(for: location)
        let clLocation = CLLocation(latitude: coordinates.latitude, longitude: coordinates.longitude)

        do {
            let weather = try await weatherService.weather(for: clLocation)
            return try convertToWeatherData(weather: weather, locationName: location, coordinates: coordinates)
        } catch {
            // Map WeatherKit errors to our error types
            if let weatherError = error as? WeatherError {
                throw weatherError
            } else {
                throw WeatherError.serviceUnavailable(.appleWeatherKit)
            }
        }
    }

    private func convertToWeatherData(weather: Weather, locationName: String, coordinates: CLLocationCoordinate2D) throws -> WeatherData {
        let currentWeather = CurrentWeather(
            temperature: weather.currentWeather.temperature.value,
            feelsLike: weather.currentWeather.apparentTemperature.value,
            humidity: Int(weather.currentWeather.humidity * 100),
            pressure: weather.currentWeather.pressure.value,
            windSpeed: weather.currentWeather.wind.speed.value,
            windDirection: Int(weather.currentWeather.wind.direction.value),
            visibility: weather.currentWeather.visibility.value,
            uvIndex: Double(weather.currentWeather.uvIndex.value),
            condition: mapWeatherCondition(weather.currentWeather.condition),
            isDay: weather.currentWeather.isDaylight
        )
        
        let location = LocationInfo(
            name: locationName,
            country: "",
            region: "",
            latitude: coordinates.latitude,
            longitude: coordinates.longitude
        )
        
        // Convert hourly forecasts (next 24 hours)
        let hourlyForecasts = weather.hourlyForecast.prefix(24).map { hourlyWeather in
            HourlyForecast(
                time: hourlyWeather.date,
                temperature: hourlyWeather.temperature.value,
                feelsLike: hourlyWeather.apparentTemperature.value,
                humidity: Int(hourlyWeather.humidity * 100),
                windSpeed: hourlyWeather.wind.speed.value,
                windDirection: Int(hourlyWeather.wind.direction.value),
                pressure: hourlyWeather.pressure.value,
                precipitation: hourlyWeather.precipitationAmount.value,
                condition: mapWeatherCondition(hourlyWeather.condition),
                isDay: hourlyWeather.isDaylight
            )
        }
        
        // Convert daily forecasts (next 7 days)
        let dailyForecasts = weather.dailyForecast.prefix(7).map { dailyWeather in
            let avgTemp = (dailyWeather.highTemperature.value + dailyWeather.lowTemperature.value) / 2
            return ForecastDay(
                date: dailyWeather.date,
                maxTemperature: dailyWeather.highTemperature.value,
                minTemperature: dailyWeather.lowTemperature.value,
                avgTemperature: avgTemp,
                maxWind: dailyWeather.wind.speed.value,
                totalPrecipitation: dailyWeather.precipitationAmountByType.precipitation.value,
                avgHumidity: 50, // WeatherKit doesn't provide daily average humidity
                condition: mapWeatherCondition(dailyWeather.condition),
                uvIndex: Double(dailyWeather.uvIndex.value),
                hours: nil
            )
        }
        
        return WeatherData(
            location: location,
            current: currentWeather,
            forecast: Array(dailyForecasts),
            source: .appleWeatherKit
        )
    }

    func searchLocations(query: String) async throws -> [LocationInfo] {
        // Apple WeatherKit doesn't have a location search API, so we'll use the geocoding service
        // and return a single result if found
        do {
            let coordinates = try await geocodingService.getCoordinates(for: query)
            let location = LocationInfo(
                name: query,
                country: "",
                region: "",
                latitude: coordinates.latitude,
                longitude: coordinates.longitude
            )
            return [location]
        } catch {
            return []
        }
    }

    private func mapWeatherCondition(_ condition: WeatherKit.WeatherCondition) -> WeatherCondition {
        // Map WeatherKit conditions to our own enum
        switch condition {
        case .clear:
            return .clear
        case .partlyCloudy:
            return .partlyCloudy
        case .cloudy, .mostlyCloudy:
            return .cloudy
        case .foggy:
            return .fog
        case .haze:
            return .mist
        case .drizzle:
            return .lightDrizzle
        case .rain, .heavyRain:
            return .lightRain
        case .snow, .heavySnow, .blowingSnow:
            return .lightSnow
        case .thunderstorms:
            return .thunderyOutbreaks
        default:
            return .clear
        }
    }
}
