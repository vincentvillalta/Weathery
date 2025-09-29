//
//  WeatherView.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import SwiftUI

struct WeatherView: View {
    @StateObject private var viewModel = WeatherViewModel()
    @State private var searchText = ""
    
    private var currentTheme: WeatherTheme {
        WeatherTheme.theme(for: viewModel.selectedService)
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    locationInputSection
                    serviceToggleSection
                    weatherContentSection
                }
                .padding()
            }
            .navigationTitle("Weather")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(currentTheme.primaryColor.opacity(0.1), for: .navigationBar)
            .refreshable {
                viewModel.retryLastSearch()
            }
        }
        .weatherTheme(currentTheme)
        .tint(currentTheme.accentColor)
        .withAsyncViewModel(viewModel)
    }
    
    private var locationInputSection: some View {
        LocationInput(
            searchText: $searchText,
            searchResults: viewModel.searchResults,
            isSearching: viewModel.isSearching,
            onLocationSelected: { location in
                viewModel.selectLocation(location)
                searchText = location.name
            },
            onSearchTextChanged: { text in
                viewModel.searchLocations(query: text)
            }
        )
    }
    
    private var serviceToggleSection: some View {
        ServiceToggle(
            selectedService: viewModel.selectedService,
            onServiceChange: { service in
                viewModel.switchService(to: service)
            }
        )
    }
    
    @ViewBuilder
    private var weatherContentSection: some View {
        if viewModel.isLoading {
            LoadingView()
        } else if let error = viewModel.error {
            ErrorView(
                error: error,
                onRetry: {
                    viewModel.retryLastSearch()
                },
                onDismiss: {
                    viewModel.clearError()
                }
            )
        } else if let weatherData = viewModel.weatherData {
            WeatherCard(weatherData: weatherData)
        } else {
            emptyStateView
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "cloud.sun")
                .font(.system(size: 64))
                .foregroundStyle(.secondary)
            
            Text("Enter a city name to get started")
                .font(.headline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(32)
        .accessibilityLabel("No weather data. Enter a city name to get started.")
    }
}

#Preview {
    WeatherView()
}
