//
//  AsyncViewModel.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//


import Combine
import SwiftUI

/// Base view model that bootstraps our dependency on streaming global state to the UI. We process actions on the `@AppStoreGlobalActor`
/// global actor, and we make state changes on the `@MainActor` so that long-running processes operate with thread safety in the background
/// and the UI is updated on the main thread.
class AsyncViewModel: ObservableObject {
    @ObservedObject var store = AppStoreGlobalActor.shared
    var tasks: [Task<Void, Never>] = []
    
    @AppStoreGlobalActor func initState() async {
        await dispatch()
        for await state in await store.$state.values {
            await receiveState(state)
        }
    }
    
    func cancelTasks() {
        for task in tasks {
            task.cancel()
        }
        tasks = []
    }
    
    func manageTask(completion: @escaping () async -> Void) {
        let task = Task { @AppStoreGlobalActor in
            await completion()
        }
        tasks.append(task)
    }
    
    /// Implement this method to auto dispatch a screen view action when loaded
    @MainActor func getScreenName() -> String? {
        return nil
    }
    
    /// Implement this method to dispatch any actions that are required to set up the view.
    @AppStoreGlobalActor func dispatch() async {
        
    }
    
    /// Implement this method to set `@Published` variables on your view model.
    @MainActor func receiveState(_ state: AppState) {
        
    }
}
