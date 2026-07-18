import Foundation

final class WeatherService: ObservableObject {
    @Published var currentTemp: Int?
    @Published var currentCode: Int = 0
    @Published var isDay: Bool = true
    @Published var forecast: [DayForecast] = []
    @Published var lastUpdated: Date?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    // Rochester, NY — zip 14617
    private let latitude = 43.23
    private let longitude = -77.59
    private let timezone = "America/New_York"

    private var refreshTimer: Timer?

    init() {
        fetch()
        startAutoRefresh()
    }

    func fetch() {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil

        let urlString = "https://api.open-meteo.com/v1/forecast"
            + "?latitude=\(latitude)"
            + "&longitude=\(longitude)"
            + "&current=temperature_2m,weather_code,is_day"
            + "&daily=temperature_2m_max,temperature_2m_min,weather_code,precipitation_probability_max"
            + "&temperature_unit=fahrenheit"
            + "&timezone=\(timezone)"
            + "&forecast_days=7"

        guard let url = URL(string: urlString) else {
            isLoading = false
            errorMessage = "Bad URL"
            return
        }

        URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isLoading = false

                if let error = error {
                    self.errorMessage = error.localizedDescription
                    return
                }

                guard let data = data else {
                    self.errorMessage = "No data"
                    return
                }

                do {
                    let response = try JSONDecoder().decode(OpenMeteoResponse.self, from: data)
                    self.processResponse(response)
                    self.lastUpdated = Date()
                } catch {
                    self.errorMessage = "Parse error"
                }
            }
        }.resume()
    }

    private func processResponse(_ response: OpenMeteoResponse) {
        // Current
        if let current = response.current {
            currentTemp = Int(round(current.temperature2m))
            currentCode = current.weatherCode
            isDay = (current.isDay ?? 1) == 1
        }

        // Daily forecast
        if let daily = response.daily {
            let dateFmt = DateFormatter()
            dateFmt.dateFormat = "yyyy-MM-dd"
            dateFmt.timeZone = TimeZone(identifier: timezone)

            var days: [DayForecast] = []
            for i in 0..<daily.time.count {
                guard let date = dateFmt.date(from: daily.time[i]) else { continue }
                days.append(DayForecast(
                    id: daily.time[i],
                    date: date,
                    high: Int(round(daily.temperatureMax[i])),
                    low: Int(round(daily.temperatureMin[i])),
                    weatherCode: daily.weatherCode[i],
                    precipChance: daily.precipitationProbabilityMax[i]
                ))
            }
            forecast = days
        }
    }

    private func startAutoRefresh() {
        // Refresh every 15 minutes (matching the SwiftBar interval)
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 900, repeats: true) { [weak self] _ in
            self?.fetch()
        }
    }

    var lastUpdatedText: String {
        guard let date = lastUpdated else { return "Never" }
        let fmt = DateFormatter()
        fmt.dateFormat = "h:mm a"
        return fmt.string(from: date)
    }

    deinit {
        refreshTimer?.invalidate()
    }
}
