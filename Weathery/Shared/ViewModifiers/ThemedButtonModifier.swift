//
//  ThemedButtonModifier.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import SwiftUI

struct ThemedButtonModifier: ViewModifier {
    @Environment(\.weatherTheme) private var theme
    let style: ButtonStyleType

    enum ButtonStyleType {
        case primary
        case secondary
        case outline
    }

    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(backgroundColor)
            .foregroundStyle(foregroundColor)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(borderColor, lineWidth: borderWidth)
            )
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var backgroundColor: Color {
        switch style {
        case .primary:
            return theme.accentColor
        case .secondary:
            return theme.secondaryColor.opacity(0.2)
        case .outline:
            return Color.clear
        }
    }

    private var foregroundColor: Color {
        switch style {
        case .primary:
            return .white
        case .secondary, .outline:
            return theme.accentColor
        }
    }

    private var borderColor: Color {
        switch style {
        case .primary, .secondary:
            return Color.clear
        case .outline:
            return theme.accentColor
        }
    }

    private var borderWidth: CGFloat {
        switch style {
        case .primary, .secondary:
            return 0
        case .outline:
            return 1
        }
    }
}

extension View {
    func themedButton(_ style: ThemedButtonModifier.ButtonStyleType = .primary) -> some View {
        modifier(ThemedButtonModifier(style: style))
    }
}
