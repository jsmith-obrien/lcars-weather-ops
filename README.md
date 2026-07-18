# LCARS Weather Ops

```
STARFLEET METEOROLOGICAL SERVICES — ATMOSPHERIC MONITORING DIVISION
MEMORANDUM · STARDATE 48642.7
SUBJECT: ATMOSPHERIC MONITORING SYSTEM — GROUND STATION
CLASSIFICATION: UNCLASSIFIED — OPEN SOURCE
```

**STATUS: OPERATIONAL** · macOS Menu Bar · Swift Package Manager

---

A macOS menu-bar application displaying current conditions and a 7-day forecast in the LCARS visual language from *Star Trek: The Next Generation*.

The menu bar icon shows a live weather SF Symbol alongside the current temperature. Clicking opens a 340 px wide LCARS panel with current conditions and a full week of forecast data.

## SENSOR ARRAYS

| Module | Function |
|---|---|
| **Current Conditions** | Temperature (°F, LCARS orange monospaced), weather icon, condition description, today's high/low |
| **7-Day Forecast** | Daily icon, high/low, and precipitation probability for each of the next 7 days |
| **Auto-Refresh** | Updates every 15 minutes from the open-meteo.com API (no API key required) |

The footer shows the station location identifier and last-updated timestamp.

## CONFIGURATION

Weather data is sourced from [open-meteo.com](https://open-meteo.com) — free, open-source, no API key required. The default coordinates are Rochester, NY (lat 43.23 / lon -77.59). To relocate, update the coordinates in `Sources/WeatherWidget/Utilities/WeatherService.swift`.

## BUILD INSTRUCTIONS

```bash
git clone https://github.com/jsmith-obrien/lcars-weather-ops
cd lcars-weather-ops
swift build -c release
# Or use the installer:
./install.sh
```

Requires macOS 13 (Ventura) or later. No external dependencies beyond open-meteo.com.

## TECH STACK

Swift · SwiftUI · AppKit · Swift Package Manager · URLSession · open-meteo.com
