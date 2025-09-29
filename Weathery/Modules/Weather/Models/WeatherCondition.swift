//
//  WeatherCondition.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Foundation

enum WeatherCondition: String, Codable, CaseIterable {
    case clear = "Clear"
    case partlyCloudy = "Partly cloudy"
    case cloudy = "Cloudy"
    case overcast = "Overcast"
    case mist = "Mist"
    case patchyRain = "Patchy rain possible"
    case patchySnow = "Patchy snow possible"
    case patchySleet = "Patchy sleet possible"
    case patchyFreezingDrizzle = "Patchy freezing drizzle possible"
    case thunderyOutbreaks = "Thundery outbreaks possible"
    case blowingSnow = "Blowing snow"
    case blizzard = "Blizzard"
    case fog = "Fog"
    case freezingFog = "Freezing fog"
    case patchyLightDrizzle = "Patchy light drizzle"
    case lightDrizzle = "Light drizzle"
    case freezingDrizzle = "Freezing drizzle"
    case heavyFreezingDrizzle = "Heavy freezing drizzle"
    case patchyLightRain = "Patchy light rain"
    case lightRain = "Light rain"
    case moderateRainAtTimes = "Moderate rain at times"
    case moderateRain = "Moderate rain"
    case heavyRainAtTimes = "Heavy rain at times"
    case heavyRain = "Heavy rain"
    case lightFreezingRain = "Light freezing rain"
    case moderateOrHeavyFreezingRain = "Moderate or heavy freezing rain"
    case lightSleet = "Light sleet"
    case moderateOrHeavySleet = "Moderate or heavy sleet"
    case patchyLightSnow = "Patchy light snow"
    case lightSnow = "Light snow"
    case patchyModerateSnow = "Patchy moderate snow"
    case moderateSnow = "Moderate snow"
    case patchyHeavySnow = "Patchy heavy snow"
    case heavySnow = "Heavy snow"
    case icePellets = "Ice pellets"
    case lightRainShower = "Light rain shower"
    case moderateOrHeavyRainShower = "Moderate or heavy rain shower"
    case torrentialRainShower = "Torrential rain shower"
    case lightSleetShowers = "Light sleet showers"
    case moderateOrHeavySleetShowers = "Moderate or heavy sleet showers"
    case lightSnowShowers = "Light snow showers"
    case moderateOrHeavySnowShowers = "Moderate or heavy snow showers"
    case lightShowersOfIcePellets = "Light showers of ice pellets"
    case moderateOrHeavyShowersOfIcePellets = "Moderate or heavy showers of ice pellets"
    case patchyLightRainWithThunder = "Patchy light rain with thunder"
    case moderateOrHeavyRainWithThunder = "Moderate or heavy rain with thunder"
    case patchyLightSnowWithThunder = "Patchy light snow with thunder"
    case moderateOrHeavySnowWithThunder = "Moderate or heavy snow with thunder"

    var icon: String {
        switch self {
        case .clear:
            return "sun.max.fill"
        case .partlyCloudy:
            return "cloud.sun.fill"
        case .cloudy, .overcast:
            return "cloud.fill"
        case .mist, .fog, .freezingFog:
            return "cloud.fog.fill"
        case .patchyRain, .patchyLightRain, .patchyLightDrizzle:
            return "cloud.drizzle.fill"
        case .lightRain, .lightDrizzle:
            return "cloud.rain.fill"
        case .moderateRain, .moderateRainAtTimes:
            return "cloud.rain.fill"
        case .heavyRain, .heavyRainAtTimes:
            return "cloud.heavyrain.fill"
        case .patchySnow, .patchyLightSnow, .lightSnow:
            return "cloud.snow.fill"
        case .moderateSnow, .patchyModerateSnow:
            return "cloud.snow.fill"
        case .heavySnow, .patchyHeavySnow:
            return "cloud.snow.fill"
        case .patchySleet, .lightSleet, .moderateOrHeavySleet:
            return "cloud.sleet.fill"
        case .patchyFreezingDrizzle, .freezingDrizzle, .heavyFreezingDrizzle:
            return "cloud.sleet.fill"
        case .lightFreezingRain, .moderateOrHeavyFreezingRain:
            return "cloud.sleet.fill"
        case .thunderyOutbreaks, .patchyLightRainWithThunder, .moderateOrHeavyRainWithThunder:
            return "cloud.bolt.rain.fill"
        case .patchyLightSnowWithThunder, .moderateOrHeavySnowWithThunder:
            return "cloud.bolt.fill"
        case .blowingSnow, .blizzard:
            return "wind.snow"
        case .icePellets, .lightShowersOfIcePellets, .moderateOrHeavyShowersOfIcePellets:
            return "cloud.hail.fill"
        case .lightRainShower, .moderateOrHeavyRainShower, .torrentialRainShower:
            return "cloud.rain.fill"
        case .lightSleetShowers, .moderateOrHeavySleetShowers:
            return "cloud.sleet.fill"
        case .lightSnowShowers, .moderateOrHeavySnowShowers:
            return "cloud.snow.fill"
        }
    }
}
