import SwiftUI

// MARK: - LCARS Color Palette

extension Color {
    static let lcarsOrange  = Color(red:1.0,  green:0.6,  blue:0.0)
    static let lcarsTan     = Color(red:1.0,  green:0.8,  blue:0.6)
    static let lcarsPink    = Color(red:0.8,  green:0.4,  blue:0.6)
    static let lcarsPurple  = Color(red:0.6,  green:0.6,  blue:0.8)
    static let lcarsBlue    = Color(red:0.4,  green:0.6,  blue:0.8)
    static let lcarsLtBlue  = Color(red:0.6,  green:0.8,  blue:1.0)
    static let lcarsGreen   = Color(red:0.4,  green:1.0,  blue:0.4)
    static let lcarsRed     = Color(red:1.0,  green:0.2,  blue:0.0)
    static let lcarsDark    = Color(red:0.04, green:0.04, blue:0.1)
    static let lcarsMid     = Color(red:0.08, green:0.08, blue:0.18)
}

struct WeatherPanelView: View {
    @ObservedObject var service: WeatherService

    var body: some View {
        VStack(spacing: 0) {
            // LCARS top bar
            lcarsHeader

            // Orange divider
            Rectangle()
                .fill(Color.lcarsOrange)
                .frame(height: 3)
                .padding(.horizontal, 8)

            // Current conditions hero
            currentConditionsView
                .padding(.horizontal, 12)
                .padding(.top, 10)
                .padding(.bottom, 8)

            // Thin divider
            Rectangle()
                .fill(Color.lcarsOrange.opacity(0.3))
                .frame(height: 1)
                .padding(.horizontal, 12)

            // 7-day forecast
            if service.forecast.isEmpty {
                VStack(spacing: 8) {
                    Spacer()
                    if service.isLoading {
                        ProgressView()
                            .controlSize(.small)
                            .tint(.lcarsOrange)
                        Text("LOADING FORECAST...")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundStyle(Color.lcarsOrange.opacity(0.5))
                    } else if let error = service.errorMessage {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 24))
                            .foregroundStyle(Color.lcarsRed)
                        Text(error.uppercased())
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundStyle(Color.lcarsRed)
                    }
                    Spacer()
                }
                .frame(minHeight: 100)
            } else {
                VStack(spacing: 0) {
                    // Forecast header
                    HStack {
                        Text("7-DAY FORECAST")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(Color.lcarsPink)
                        Spacer()
                    }
                    .padding(.horizontal, 14)
                    .padding(.top, 6)
                    .padding(.bottom, 2)

                    ForEach(service.forecast) { day in
                        ForecastDayRow(day: day, tempRange: globalTempRange)
                        if day.id != service.forecast.last?.id {
                            Rectangle()
                                .fill(Color.lcarsPurple.opacity(0.15))
                                .frame(height: 1)
                                .padding(.horizontal, 14)
                        }
                    }
                }
                .padding(.vertical, 2)
            }

            // Bottom divider
            Rectangle()
                .fill(Color.lcarsOrange.opacity(0.3))
                .frame(height: 1)
                .padding(.horizontal, 12)

            // Footer
            footerView
                .padding(.horizontal, 12)
                .padding(.vertical, 6)

            // LCARS bottom bar
            lcarsFooterBar
        }
        .frame(width: 340)
        .background(Color.black)
    }

    // MARK: - LCARS Header

    private var lcarsHeader: some View {
        HStack(spacing: 0) {
            // Orange elbow
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.lcarsOrange)
                .frame(width: 60, height: 36)
                .overlay(
                    Text("LCARS")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.black)
                )

            Spacer().frame(width: 10)

            VStack(alignment: .leading, spacing: 1) {
                Text("WEATHER OPERATIONS")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Color.lcarsTan)
                Text("ATMOSPHERIC MONITORING SYSTEM")
                    .font(.system(size: 8, weight: .regular, design: .monospaced))
                    .foregroundStyle(Color.lcarsOrange.opacity(0.5))
            }

            Spacer()

            // Status pill
            RoundedRectangle(cornerRadius: 6)
                .fill(statusPillColor)
                .frame(width: 55, height: 36)
                .overlay(
                    Text(statusPillText)
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(.black)
                )
        }
        .padding(.horizontal, 8)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    private var statusPillColor: Color {
        if service.isLoading { return .lcarsBlue }
        if service.errorMessage != nil { return .lcarsRed }
        return .lcarsGreen
    }

    private var statusPillText: String {
        if service.isLoading { return "SYNC" }
        if service.errorMessage != nil { return "ERROR" }
        return "ONLINE"
    }

    // MARK: - Current Conditions

    private var currentConditionsView: some View {
        HStack(spacing: 12) {
            // Big weather icon
            Image(systemName: WeatherCondition.symbol(for: service.currentCode, isDay: service.isDay))
                .font(.system(size: 32))
                .foregroundStyle(lcarsIconColor)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 2) {
                // Temperature
                HStack(alignment: .top, spacing: 1) {
                    Text(service.currentTemp.map { "\($0)" } ?? "—")
                        .font(.system(size: 36, weight: .light, design: .monospaced))
                        .foregroundStyle(Color.lcarsOrange)
                    Text("\u{00B0}F")
                        .font(.system(size: 14, weight: .regular, design: .monospaced))
                        .foregroundStyle(Color.lcarsOrange.opacity(0.5))
                        .offset(y: 4)
                }

                // Condition description
                Text(WeatherCondition.description(for: service.currentCode).uppercased())
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(Color.lcarsTan.opacity(0.7))
            }

            Spacer()

            // Today's high/low
            if let today = service.forecast.first {
                VStack(alignment: .trailing, spacing: 3) {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(Color.lcarsOrange)
                        Text("\(today.high)\u{00B0}")
                            .font(.system(size: 13, weight: .medium, design: .monospaced))
                            .foregroundStyle(Color.lcarsOrange)
                    }
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.down")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(Color.lcarsBlue)
                        Text("\(today.low)\u{00B0}")
                            .font(.system(size: 13, weight: .medium, design: .monospaced))
                            .foregroundStyle(Color.lcarsBlue)
                    }
                }
            }
        }
    }

    // MARK: - Footer

    private var footerView: some View {
        HStack {
            Text("ROCHESTER, NY")
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundStyle(Color.lcarsOrange.opacity(0.4))

            Spacer()

            Text(service.lastUpdatedText.uppercased())
                .font(.system(size: 9, design: .monospaced))
                .foregroundStyle(Color.lcarsOrange.opacity(0.3))

            // Refresh
            Button {
                service.fetch()
            } label: {
                if service.isLoading {
                    ProgressView()
                        .controlSize(.small)
                        .scaleEffect(0.7)
                        .tint(.lcarsOrange)
                } else {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.system(size: 10))
                        .foregroundStyle(Color.lcarsOrange.opacity(0.5))
                }
            }
            .buttonStyle(.borderless)
            .help("Refresh")
            .disabled(service.isLoading)
            .frame(width: 20)

            // Quit
            Button {
                NSApplication.shared.terminate(nil)
            } label: {
                Image(systemName: "power")
                    .font(.system(size: 9))
                    .foregroundStyle(Color.lcarsRed.opacity(0.5))
            }
            .buttonStyle(.borderless)
            .help("Quit Weather")
            .frame(width: 20)
        }
    }

    // MARK: - LCARS Footer Bar

    private var lcarsFooterBar: some View {
        HStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.lcarsPink.opacity(0.4))
                .frame(height: 8)
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.lcarsPurple.opacity(0.4))
                .frame(width: 40, height: 8)
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.lcarsBlue.opacity(0.4))
                .frame(width: 60, height: 8)
        }
        .padding(.horizontal, 8)
        .padding(.bottom, 8)
    }

    // MARK: - Helpers

    private var globalTempRange: ClosedRange<Int> {
        guard !service.forecast.isEmpty else { return 0...100 }
        let lo = service.forecast.map(\.low).min() ?? 0
        let hi = service.forecast.map(\.high).max() ?? 100
        return lo...hi
    }

    private var lcarsIconColor: Color {
        switch WeatherCondition.color(for: service.currentCode) {
        case "yellow": return .lcarsOrange
        case "blue": return .lcarsBlue
        case "cyan": return .lcarsLtBlue
        case "purple": return .lcarsPurple
        default: return .lcarsTan
        }
    }
}
