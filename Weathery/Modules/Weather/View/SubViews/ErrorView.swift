//
//  ErrorView.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//


import SwiftUI

struct ErrorView: View {
    let error: WeatherError
    let onRetry: () -> Void
    let onDismiss: () -> Void
    @Environment(\.weatherTheme) private var theme

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: errorIcon)
                .font(.system(size: 48))
                .foregroundStyle(.red)

            Text("Something went wrong")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundStyle(.primary)

            Text(error.localizedDescription)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            HStack(spacing: 12) {
                Button("Dismiss") {
                    onDismiss()
                }
                .themedButton(.outline)
                .accessibilityLabel("Dismiss error")

                Button("Retry") {
                    onRetry()
                }
                .themedButton(.primary)
                .accessibilityLabel("Retry last action")
            }
        }
        .themedCard()
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Error: \(error.localizedDescription)")
    }

    private var errorIcon: String {
        switch error {
        case .invalidLocation:
            return "location.slash"
        case .serviceUnavailable, .apiError:
            return "server.rack"
        case .networkError:
            return "wifi.slash"
        case .rateLimitExceeded:
            return "clock.badge.exclamationmark"
        case .dataParsingError, .unknown:
            return "exclamationmark.triangle"
        }
    }
}
