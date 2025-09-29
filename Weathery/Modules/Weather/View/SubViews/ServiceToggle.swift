//
//  ServiceToggle.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import SwiftUI

struct ServiceToggle: View {
    let selectedService: WeatherServiceProvider
    let onServiceChange: (WeatherServiceProvider) -> Void
    @Environment(\.weatherTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Weather Service")
                .font(.headline)
                .foregroundStyle(.primary)

            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 8) {
                ForEach(WeatherServiceProvider.allCases, id: \.self) { service in
                    Button(action: {
                        onServiceChange(service)
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: WeatherTheme.theme(for: service).serviceIcon)
                                .font(.caption)
                            Text(service.displayName)
                                .font(.caption)
                                .fontWeight(.medium)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .background(
                            selectedService == service
                                ? theme.accentColor
                                : Color.clear
                        )
                        .foregroundStyle(
                            selectedService == service
                                ? Color.white
                                : theme.primaryColor
                        )
                        .clipShape(
                            RoundedRectangle(cornerRadius: 8)
                        )
                    }
                    .accessibilityLabel("\(service.displayName) weather service")
                    .accessibilityAddTraits(selectedService == service ? [.isSelected] : [])
                }
            }
            .padding(4)
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Weather service selection")
    }
}
