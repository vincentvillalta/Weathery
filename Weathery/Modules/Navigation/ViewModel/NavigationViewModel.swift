//
//  NavigationViewModel.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Combine
import SwiftUI

final class NavigationViewModel: AsyncViewModel {
    @Published var selectedTab: AppTab = .weather

    var selectedTabBinding: Binding<AppTab> {
        Binding(
            get: { self.selectedTab },
            set: { newTab in
                self.setTab(newTab)
            }
        )
    }

    @AppStoreGlobalActor
    override func dispatch() async {
        // No initial dispatch needed for navigation
    }

    @MainActor
    override func receiveState(_ state: AppState) {
        selectedTab = state.navigation.selectedTab
    }

    func setTab(_ tab: AppTab) {
        manageTask { [self] in
            await store.dispatch(.navigation(.setTab(tab)))
        }
    }
}