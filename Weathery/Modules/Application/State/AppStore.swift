//
//  AppStoreGlobalActor.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//


import Combine

@globalActor
final class AppStoreGlobalActor {
    static var shared = AppStore()
}

actor AppStore: ObservableObject {
    @MainActor @Published private(set) var state = AppState()

    private var middleware: [Middleware] = []

    init() {
        middleware = [
            weatherMiddleware,
            navigationMiddleware
        ]
    }

    func dispatch(_ action: AppAction) {
        Task {
            await processAction(action)
        }
    }

    private func processAction(_ action: AppAction) async {
        print("Action: \(action)")
        for middleware in middleware {
            if let actionStream = await middleware(state, action) {
                Task {
                    for await newAction in actionStream {
                        await processAction(newAction)
                    }
                }
            }
        }

        await MainActor.run {
            print("Reduce Action: \(action)")
            appReducer(state: &state, action: action)
        }
    }
}
