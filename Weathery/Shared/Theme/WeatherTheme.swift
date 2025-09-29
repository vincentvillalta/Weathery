//
//  WeatherTheme.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//


import SwiftUI

struct WeatherTheme {
    let primaryColor: Color
    let secondaryColor: Color
    let accentColor: Color
    let backgroundColor: Color
    let cardGradient: LinearGradient
    let serviceName: String
    let serviceIcon: String

    static func theme(for provider: WeatherServiceProvider) -> WeatherTheme {
        switch provider {
        case .openWeatherMap:
            return WeatherTheme(
                primaryColor: .orange,
                secondaryColor: .orange.opacity(0.7),
                accentColor: .orange,
                backgroundColor: Color(.white),
                cardGradient: LinearGradient(
                    colors: [.orange.opacity(0.1), .orange.opacity(0.05)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                serviceName: "OpenWeatherMap",
                serviceIcon: "sun.max.circle.fill"
            )

        case .appleWeatherKit:
            return WeatherTheme(
                primaryColor: .indigo,
                secondaryColor: .indigo.opacity(0.7),
                accentColor: .indigo,
                backgroundColor: Color(.white),
                cardGradient: LinearGradient(
                    colors: [.indigo.opacity(0.1), .indigo.opacity(0.05)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                serviceName: "Apple WeatherKit",
                serviceIcon: "applelogo.circle.fill"
            )
        }
    }
}
