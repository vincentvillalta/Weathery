//
//  MainTabView.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import SwiftUI

struct MainTabView: View {
    @StateObject private var viewModel = NavigationViewModel()

    var body: some View {
        TabView(selection: viewModel.selectedTabBinding) {
            WeatherView()
                .tabItem {
                    Image(systemName: AppTab.weather.icon)
                    Text(AppTab.weather.displayName)
                }
                .tag(AppTab.weather)

            SettingsView()
                .tabItem {
                    Image(systemName: AppTab.settings.icon)
                    Text(AppTab.settings.displayName)
                }
                .tag(AppTab.settings)
        }
        .withAsyncViewModel(viewModel)
    }
}

#Preview {
    MainTabView()
}