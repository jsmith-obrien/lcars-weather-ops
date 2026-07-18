import SwiftUI

@main
struct WeatherWidgetApp: App {
    @StateObject private var service = WeatherService()

    var body: some Scene {
        MenuBarExtra {
            WeatherPanelView(service: service)
        } label: {
            HStack(spacing: 2) {
                Image(systemName: WeatherCondition.symbol(for: service.currentCode, isDay: service.isDay))
                    .font(.system(size: 12))
                Text(service.currentTemp.map { "\($0)\u{00B0}" } ?? "\u{2014}\u{00B0}")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
            }
        }
        .menuBarExtraStyle(.window)
    }
}
