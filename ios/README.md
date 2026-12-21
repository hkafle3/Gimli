# iOS app

SwiftUI app (iOS 26+, iPhone). Open `ios/gimli/gimli.xcodeproj` in Xcode and press Run.

## What's here

- `Sensor/BarbellSensor.swift`: the `BarbellSensor` protocol and `MockBarbellSensor`, which simulates sets of 5–8 reps so the app works before the hardware exists. The real Bluetooth sensor will be a second type that conforms to the same protocol.
- `Sensor/RepCounter.swift`: baseline rep counter (bar goes below one line, then back above another). The trained model replaces this later.
- `Model/`: SwiftData models (`Workout`, `LiftSet`) and `SessionModel`, which runs a live session and logs a set by itself once the bar rests for 4 s.
- `Views/`: Today, live Session and History screens, plus the shared theme (website palette, axe mark, glass cards).

## Using the prototype board

1. Power the board (USB or battery). Nothing to pair in iOS Settings.
2. Run the app on a real iPhone (the Simulator has no Bluetooth).
3. On Today, choose **Prototype board**, then **Test sensor**. Allow Bluetooth when asked.
4. Once it says Connected, move the board up and down and watch the filtered bar-height line.
   **Begin session** now counts reps from the board.

Code: `Sensor/BLEBarbellSensor.swift` (connection), `Sensor/IMUReading.swift` (packet decoding and the
first-pass filter that turns motion into bar height; tune it with recorded data).

## Before TestFlight

- Set a real bundle ID (currently Xcode's placeholder) and your team under Signing & Capabilities.
- Add an app icon and the Bluetooth usage description once the real sensor is wired in.
