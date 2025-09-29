//
//  LoadingView.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//


import SwiftUI

struct LoadingView: View {
    let message: String

    init(message: String = "Loading weather data...") {
        self.message = message
    }

    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.2)
                .tint(.accentColor)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(32)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Loading: \(message)")
    }
}
