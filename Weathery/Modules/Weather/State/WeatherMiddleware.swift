//
//  WeatherMiddleware.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Foundation

@AppStoreGlobalActor
let weatherMiddleware: Middleware = { state, action in
    switch action {
        case .weather(let weatherAction):
            switch weatherAction {
                case .fetchWeather(let location):
                    guard !location.isEmpty else {
                        return await justAction(.weather(.weatherError(.invalidLocation(location))))
                    }
                    
                    do {
                        let weatherService = await WeatherServiceFactory.createService(for: state.weather.selectedService)
                        let weatherData = try await weatherService.fetchWeather(for: location)
                        return await justAction(.weather(.weatherLoaded(weatherData)))
                    } catch let error as WeatherError {
                        return await justAction(.weather(.weatherError(error)))
                    } catch {
                        return await justAction(.weather(.weatherError(.unknown(error.localizedDescription))))
                    }
                    
                case .switchService(let newService):
                    guard let lastLocation = state.weather.lastSearchedLocation, !lastLocation.isEmpty else {
                        return nil
                    }
                    return await justAction(.weather(.fetchWeather(lastLocation)))
                    
                case .weatherLoaded(let weatherData):
                    return await justAction(.weather(.addToSearchHistory(weatherData.location.name)))
                    
                case .searchLocations(let query):
                    guard let locationSearchService = await ServiceContainer.resolve(LocationSearchServiceProtocol.self) else {
                        return await justAction(.app(.setError(.developer("LocationSearchServiceProtocol not registered"))))
                    }
                    
                    do {
                        let locations = try await locationSearchService.searchLocations(query: query, using: state.weather.selectedService)
                        return await justAction(.weather(.locationsLoaded(locations)))
                    } catch let error as WeatherError {
                        return await justAction(.weather(.locationSearchError(error)))
                    } catch {
                        return await justAction(.weather(.locationSearchError(.unknown(error.localizedDescription))))
                    }
                    
                default:
                    break
            }
        default:
            break
    }
    return nil
}
