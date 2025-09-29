//
//  WeatheryApp.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import SwiftUI

@main
struct WeatheryApp: App {
    init() {
        registerServices()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

extension WeatheryApp {
    private func registerServices() {
        // Register NetworkClient
        ServiceContainer.register(NetworkClientProtocol.self, with: NetworkClient())
        
        // Register LocationSearchService
        let networkClient = ServiceContainer.resolve(NetworkClientProtocol.self)!
        ServiceContainer.register(LocationSearchServiceProtocol.self, with: LocationSearchService(networkClient: networkClient))
        
        print("✅ All services registered successfully")
    }
}
