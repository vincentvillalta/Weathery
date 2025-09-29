//
//  WeatherCard.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import SwiftUI

struct WeatherCard: View {
    let weatherData: WeatherData
    @Environment(\.weatherTheme) private var theme

    var body: some View {
        VStack(spacing: 16) {
            serviceHeaderSection
            locationSection
            temperatureSection
            conditionSection
            detailsSection
        }
        .themedCard()
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityDescription)
    }

    private var serviceHeaderSection: some View {
        HStack {
            Image(systemName: theme.serviceIcon)
                .foregroundStyle(theme.accentColor)

            Text(theme.serviceName)
                .font(.caption)
                .foregroundStyle(theme.secondaryColor)

            Spacer()

            Text("Updated \(weatherData.lastUpdated, format: .dateTime.hour().minute())")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }

    private var locationSection: some View {
        VStack(spacing: 4) {
            Text(weatherData.location.name)
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundStyle(.primary)

            if let region = weatherData.location.region {
                Text("\(region), \(weatherData.location.country)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                Text(weatherData.location.country)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .multilineTextAlignment(.center)
    }

    private var temperatureSection: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("\(Int(weatherData.current.temperature))°")
                    .font(.system(size: 64, weight: .thin))
                    .foregroundStyle(.primary)

                Text("Feels like \(Int(weatherData.current.feelsLike))°")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: weatherData.current.condition.icon)
                .font(.system(size: 48))
                .foregroundStyle(.yellow)
        }
    }

    private var conditionSection: some View {
        Text(weatherData.current.condition.rawValue)
            .font(.title3)
            .fontWeight(.medium)
            .foregroundStyle(.primary)
            .frame(maxWidth: .infinity)
    }

    private var detailsSection: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
            DetailRow(
                icon: "humidity",
                label: "Humidity",
                value: "\(weatherData.current.humidity)%"
            )

            DetailRow(
                icon: "wind",
                label: "Wind",
                value: "\(Int(weatherData.current.windSpeed)) km/h"
            )

            DetailRow(
                icon: "barometer",
                label: "Pressure",
                value: "\(Int(weatherData.current.pressure)) hPa"
            )

            DetailRow(
                icon: "eye",
                label: "Visibility",
                value: "\(Int(weatherData.current.visibility)) km"
            )
        }
    }

    private var accessibilityDescription: String {
        let location = weatherData.location.region != nil
            ? "\(weatherData.location.name), \(weatherData.location.region!), \(weatherData.location.country)"
            : "\(weatherData.location.name), \(weatherData.location.country)"

        return """
        Weather for \(location).
        Current temperature \(Int(weatherData.current.temperature)) degrees, feels like \(Int(weatherData.current.feelsLike)) degrees.
        Conditions: \(weatherData.current.condition.rawValue).
        Humidity \(weatherData.current.humidity) percent,
        Wind speed \(Int(weatherData.current.windSpeed)) kilometers per hour,
        Pressure \(Int(weatherData.current.pressure)) hectopascals,
        Visibility \(Int(weatherData.current.visibility)) kilometers.
        """
    }
}
