//
//  SettingsViewModel.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Combine
import SwiftUI

final class SettingsViewModel: AsyncViewModel {
    @Published var selectedService: WeatherServiceProvider = .openWeatherMap

    @AppStoreGlobalActor
    override func dispatch() async {
        // No initial dispatch needed for settings
    }

    @MainActor
    override func receiveState(_ state: AppState) {
        selectedService = state.weather.selectedService
    }

    func selectWeatherService(_ service: WeatherServiceProvider) {
        manageTask { [self] in
            await store.dispatch(.weather(.switchService(service)))
        }
    }
}