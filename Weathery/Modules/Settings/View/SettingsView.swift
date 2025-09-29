//
//  SettingsView.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import SwiftUI

struct SettingsView: View {
    @StateObject private var viewModel = SettingsViewModel()

    private var currentTheme: WeatherTheme {
        WeatherTheme.theme(for: viewModel.selectedService)
    }

    var body: some View {
        NavigationStack {
            Form {
                weatherServiceSection
                aboutSection
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .weatherTheme(currentTheme)
        }
        .weatherTheme(currentTheme)
        .withAsyncViewModel(viewModel)
    }

    private var weatherServiceSection: some View {
        Section("Weather Service") {
            ForEach(WeatherServiceProvider.allCases, id: \.self) { service in
                HStack {
                    Image(systemName: serviceIcon(for: service))
                        .foregroundStyle(serviceColor(for: service))
                        .frame(width: 24)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(service.displayName)
                            .font(.body)
                        Text(serviceDescription(for: service))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    if viewModel.selectedService == service {
                        Image(systemName: "checkmark")
                            .foregroundStyle(currentTheme.accentColor)
                            .fontWeight(.semibold)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    viewModel.selectWeatherService(service)
                }
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isButton)
                .accessibilityHint("Tap to select \(service.displayName) as weather service")
            }
        }
    }

    private var aboutSection: some View {
        Section("About") {
            HStack {
                Image(systemName: "info.circle")
                    .foregroundStyle(.blue)
                    .frame(width: 24)
                Text("Version")
                Spacer()
                Text("1.0.0")
                    .foregroundStyle(.secondary)
            }

            HStack {
                Image(systemName: "person.circle")
                    .foregroundStyle(.green)
                    .frame(width: 24)
                Text("Developer")
                Spacer()
                Text("Vincent Villalta")
                    .foregroundStyle(.secondary)
            }

            HStack {
                Image(systemName: "star.circle")
                    .foregroundStyle(.yellow)
                    .frame(width: 24)
                Text("Architecture")
                Spacer()
                Text("Redux + SwiftUI")
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func serviceIcon(for service: WeatherServiceProvider) -> String {
        switch service {
        case .openWeatherMap:
            return "sun.max.fill"
        case .appleWeatherKit:
            return "apple.logo"
        }
    }

    private func serviceColor(for service: WeatherServiceProvider) -> Color {
        WeatherTheme.theme(for: service).primaryColor
    }

    private func serviceDescription(for service: WeatherServiceProvider) -> String {
        switch service {
        case .openWeatherMap:
            return "Popular weather API with global coverage"
        case .appleWeatherKit:
            return "Native iOS weather service"
        }
    }
}

#Preview {
    SettingsView()
}
