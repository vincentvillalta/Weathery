//
//  ThemedCardModifier.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import SwiftUI

struct ThemedCardModifier: ViewModifier {
    @Environment(\.weatherTheme) private var theme

    func body(content: Content) -> some View {
        content
            .padding(20)
            .background(theme.cardGradient)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(theme.primaryColor.opacity(0.2), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: theme.primaryColor.opacity(0.1), radius: 8, y: 4)
    }
}

extension View {
    func themedCard() -> some View {
        modifier(ThemedCardModifier())
    }
}
