# iOS app

SwiftUI app (iOS 26+, iPhone). Open `ios/gimli/gimli.xcodeproj` in Xcode and press Run.

## What's here

- `Sensor/BarbellSensor.swift`: the `BarbellSensor` protocol and `MockBarbellSensor`, which simulates sets of 5–8 reps so the app works before the hardware exists. The real Bluetooth sensor will be a second type that conforms to the same protocol.
- `Sensor/RepCounter.swift`: baseline rep counter (bar goes below one line, then back above another). The trained model replaces this later.
- `Model/`: SwiftData models (`Workout`, `LiftSet`) and `SessionModel`, which runs a live session and logs a set by itself once the bar rests for 4 s.
- `Views/`: Today, live Session and History screens, plus the shared theme (website palette, axe mark, glass cards).

## Before TestFlight

- Set a real bundle ID (currently Xcode's placeholder) and your team under Signing & Capabilities.
- Add an app icon and the Bluetooth usage description once the real sensor is wired in.
