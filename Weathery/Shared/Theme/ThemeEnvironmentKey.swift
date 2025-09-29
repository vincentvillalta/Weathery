//
//  ThemeEnvironmentKey.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import SwiftUI

private struct ThemeEnvironmentKey: EnvironmentKey {
    static let defaultValue = WeatherTheme.theme(for: .openWeatherMap)
}

extension EnvironmentValues {
    var weatherTheme: WeatherTheme {
        get { self[ThemeEnvironmentKey.self] }
        set { self[ThemeEnvironmentKey.self] = newValue }
    }
}

extension View {
    func weatherTheme(_ theme: WeatherTheme) -> some View {
        environment(\.weatherTheme, theme)
    }
}
