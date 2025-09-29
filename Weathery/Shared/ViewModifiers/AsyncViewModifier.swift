//
//  AsyncViewModifier.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import SwiftUI

struct AsyncViewModifier: ViewModifier {
    let asyncViewModel: AsyncViewModel

    func body(content: Content) -> some View {
        content
            .task { await asyncViewModel.initState() }
            .onDisappear { asyncViewModel.cancelTasks() }
    }
}

extension View {
    func withAsyncViewModel(_ viewModel: AsyncViewModel) -> some View {
        modifier(AsyncViewModifier(asyncViewModel: viewModel))
    }
}
