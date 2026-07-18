import SwiftUI

struct ForecastDayRow: View {
    let day: DayForecast
    let tempRange: ClosedRange<Int>

    var body: some View {
        HStack(spacing: 0) {
            // Day name
            Text(day.dayName.uppercased())
                .font(.system(size: 10, weight: day.dayName == "Today" ? .bold : .medium, design: .monospaced))
                .foregroundStyle(day.dayName == "Today" ? Color.lcarsOrange : Color.lcarsTan.opacity(0.7))
                .frame(width: 72, alignment: .leading)

            // Weather icon
            Image(systemName: WeatherCondition.symbol(for: day.weatherCode))
                .font(.system(size: 13))
                .foregroundStyle(iconColor)
                .frame(width: 24)

            // Precip chance
            Text(day.precipChance > 0 ? "\(day.precipChance)%" : "")
                .font(.system(size: 9, design: .monospaced))
                .foregroundStyle(Color.lcarsBlue.opacity(0.7))
                .frame(width: 32, alignment: .trailing)

            Spacer().frame(width: 8)

            // Low temp
            Text("\(day.low)\u{00B0}")
                .font(.system(size: 11, weight: .regular, design: .monospaced))
                .foregroundStyle(Color.lcarsBlue.opacity(0.6))
                .frame(width: 30, alignment: .trailing)

            Spacer().frame(width: 6)

            // Temperature range bar (LCARS styled)
            GeometryReader { geo in
                let totalSpan = max(CGFloat(tempRange.upperBound - tempRange.lowerBound), 1)
                let barStart = CGFloat(day.low - tempRange.lowerBound) / totalSpan
                let barEnd = CGFloat(day.high - tempRange.lowerBound) / totalSpan

                ZStack(alignment: .leading) {
                    // Track
                    Capsule()
                        .fill(Color.lcarsDark)
                        .frame(height: 4)

                    // Filled bar — LCARS gradient
                    Capsule()
                        .fill(barGradient)
                        .frame(
                            width: max((barEnd - barStart) * geo.size.width, 4),
                            height: 4
                        )
                        .offset(x: barStart * geo.size.width)
                }
                .frame(height: geo.size.height)
            }
            .frame(height: 4)
            .frame(maxWidth: .infinity)

            Spacer().frame(width: 6)

            // High temp
            Text("\(day.high)\u{00B0}")
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundStyle(Color.lcarsOrange)
                .frame(width: 30, alignment: .trailing)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 5)
        .help("\(day.fullDayName): \(WeatherCondition.description(for: day.weatherCode)), \(day.low)\u{00B0}–\(day.high)\u{00B0}F" + (day.precipChance > 0 ? ", \(day.precipChance)% precip" : ""))
    }

    private var iconColor: Color {
        switch WeatherCondition.color(for: day.weatherCode) {
        case "yellow": return .lcarsOrange
        case "blue": return .lcarsBlue
        case "cyan": return .lcarsLtBlue
        case "purple": return .lcarsPurple
        default: return .lcarsTan.opacity(0.5)
        }
    }

    private var barGradient: LinearGradient {
        LinearGradient(
            colors: [.lcarsBlue, .lcarsLtBlue, .lcarsGreen, .lcarsTan, .lcarsOrange, .lcarsRed],
            startPoint: .leading,
            endPoint: .trailing
        )
    }
}
