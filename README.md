# Gimli

Seamless strength-training tracking for high-end gyms. A sensor on the bar records every rep, and an iOS app turns it into a clean workout log, with no manual entry.

## Vision

- **Audience:** high-end and commercial gyms, with attention to serving women lifters well.
- **System:** a wrist band (in the spirit of Whoop), dumbbell and barbell sensor integration, and an iOS app.
- **Design principle:** Apple-like focus on form and function, with clear, structured communication in the McKinsey style.

## MVP (prototype)

A barbell-mounted sensor streams motion data to the iOS app, which detects the exercise, counts reps and logs sets.

- Training data comes from Saba's and Hardik's own routine workouts.
- Scope starts with the most common lifts (reference list: [Strength Level](https://strengthlevel.com)). See [docs/exercises.md](docs/exercises.md).

## Deliverables

| # | Deliverable | Folder |
|---|-------------|--------|
| 1 | Website | [`website/`](website/) |
| 2 | Phone app (iOS) | [`ios/`](ios/) |
| 3 | Paper | [`paper/`](paper/) |

Supporting work:

- [`firmware/`](firmware/): barbell sensor firmware
- [`ml/`](ml/): data collection, labelling and exercise/rep models
- [`docs/`](docs/): design principles, specs and decisions

## Team

- Hardik Kafle ([@hkafle3](https://github.com/hkafle3))
- Saba ([@smumladze](https://github.com/smumladze))
