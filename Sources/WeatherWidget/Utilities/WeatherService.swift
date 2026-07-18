import Foundation

final class WeatherService: ObservableObject {
    @Published var currentTemp: Int?
    @Published var currentCode: Int = 0
    @Published var isDay: Bool = true
    @Published var forecast: [DayForecast] = []
    @Published var lastUpdated: Date?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var location: LocationSettings = .defaultLocation
    @Published var locationSearchResults: [GeocodingResult] = []
    @Published var isLocationSearching: Bool = false

    private static let locationKey = "weather.location"
    private var refreshTimer: Timer?

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.locationKey),
           let saved = try? JSONDecoder().decode(LocationSettings.self, from: data) {
            location = saved
        }
        fetch()
        startAutoRefresh()
    }

    func fetch() {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil

        let lat = location.latitude
        let lon = location.longitude
        let tz  = location.timezone

        let urlString = "https://api.open-meteo.com/v1/forecast"
            + "?latitude=\(lat)"
            + "&longitude=\(lon)"
            + "&current=temperature_2m,weather_code,is_day"
            + "&daily=temperature_2m_max,temperature_2m_min,weather_code,precipitation_probability_max"
            + "&temperature_unit=fahrenheit"
            + "&timezone=\(tz)"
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
                    self.processResponse(response, timezone: self.location.timezone)
                    self.lastUpdated = Date()
                } catch {
                    self.errorMessage = "Parse error"
                }
            }
        }.resume()
    }

    func searchLocation(_ query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else {
            locationSearchResults = []
            return
        }
        isLocationSearching = true
        let encoded = trimmed.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? trimmed
        let urlString = "https://geocoding-api.open-meteo.com/v1/search?name=\(encoded)&count=5&language=en&format=json"
        guard let url = URL(string: urlString) else {
            isLocationSearching = false
            return
        }
        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isLocationSearching = false
                guard let data = data,
                      let response = try? JSONDecoder().decode(GeocodingResponse.self, from: data) else {
                    self.locationSearchResults = []
                    return
                }
                self.locationSearchResults = response.results ?? []
            }
        }.resume()
    }

    func applyLocation(_ result: GeocodingResult) {
        var name = result.name.uppercased()
        if let state = result.admin1 { name += ", \(state.uppercased())" }
        name += ", \(result.countryCode.uppercased())"

        let newLocation = LocationSettings(
            name: name,
            latitude: result.latitude,
            longitude: result.longitude,
            timezone: result.timezone
        )
        location = newLocation
        if let data = try? JSONEncoder().encode(newLocation) {
            UserDefaults.standard.set(data, forKey: Self.locationKey)
        }
        locationSearchResults = []
        currentTemp = nil
        forecast = []
        fetch()
    }

    func clearLocationSearch() {
        locationSearchResults = []
    }

    private func processResponse(_ response: OpenMeteoResponse, timezone: String) {
        if let current = response.current {
            currentTemp = Int(round(current.temperature2m))
            currentCode = current.weatherCode
            isDay = (current.isDay ?? 1) == 1
        }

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
