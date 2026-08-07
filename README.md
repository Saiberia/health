# HealthPulse

Open-source health tracking alternative to Bevel/WHOOP/Google Health. A cross-platform Flutter application that tracks sleep, heart rate, HRV, workouts, and provides AI-powered coaching insights.

## Features

- **Sleep Tracking**: Hypnogram visualization, sleep stages analysis, sleep score calculation
- **Heart Rate Monitoring**: Daily HR zones, HRV trends with 30-day baseline, resting heart rate history
- **Workout Logging**: TRIMP-based strain calculation (0-21 scale)
- **Recovery Score**: Personalized recovery metrics based on HRV, RHR, sleep, and strain
- **Local-First**: All data stored on-device using SQLite (drift)
- **Cross-Platform Sync**: 
  - Local Wi-Fi sync via mDNS discovery (no internet required)
  - AES-256 encrypted file export/import
- **AI Coach**: Optional BYOK (Bring Your Own Key) for OpenAI-compatible APIs
- **Privacy-Focused**: No analytics, no cloud by default, data never leaves device except explicit sync

## Tech Stack

- Flutter 3.24+ / Dart 3
- Riverpod 2 (state management)
- Drift (SQLite database)
- fl_chart (visualizations)
- Health Connect API (Android health data)
- Shelf + NSD (local sync server)
- Encrypt (AES-256 encryption)

## Building

### Prerequisites

```bash
# Install Flutter 3.24+
flutter --version

# Enable desktop platforms (optional)
flutter config --enable-windows-desktop
flutter config --enable-linux-desktop
```

### Build Android APK

```bash
flutter pub get
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

### Build Windows Desktop

```bash
flutter pub get
flutter build windows --release
```

Output: `build/windows/x64/runner/Release/`

### Build Linux Desktop

```bash
sudo apt-get install -y clang cmake ninja-build pkg-config libgtk-3-dev
flutter pub get
flutter build linux --release
```

Output: `build/linux/x64/release/bundle/`

## Sync Guide

### Local Network Sync (Wi-Fi)

1. **On Android device** (acting as server):
   - Go to Settings → Sync
   - Tap "Start Sync Server"
   - Keep app open

2. **On Desktop** (acting as client):
   - Go to Sync screen
   - Tap "Find Devices"
   - Select discovered device
   - Tap "Sync Now"

The sync uses mDNS discovery (`_healthpulse._tcp.`) and REST API over local Wi-Fi. No internet connection required.

### File Export/Import

1. **Export**: Settings → Sync → Export
   - Creates encrypted `.enc` file in Documents folder
   - Uses AES-256 encryption

2. **Import**: Settings → Sync → Import
   - Select `.enc` file
   - Data merges with existing database (last-write-wins by UUID)

## Database Schema

Tables:
- `sleep_sessions`: Sleep duration, efficiency, stages percentages
- `sleep_stages`: Individual sleep stage segments (hypnogram)
- `heart_rate_samples`: Timestamped HR readings
- `hrv_samples`: HRV RMSSD measurements
- `steps_daily`: Daily step counts with goals
- `workouts`: Exercise sessions with metrics
- `daily_metrics`: Aggregated daily scores (recovery, strain, etc.)
- `sync_metadata`: Sync timestamps and state

All tables use UUID primary keys and `updated_at` timestamps for incremental sync.

## Algorithms

### Sleep Score (0-100)
```
Score = 0.3×duration_norm + 0.3×efficiency_norm + 0.2×deep_norm + 0.2×rem_norm

Optimal ranges:
- Duration: 7-9 hours (420-540 min)
- Efficiency: ≥85%
- Deep sleep: 15-25%
- REM sleep: 20-25%
```

### Recovery Score (0-100)
```
Score = 0.4×hrv_norm + 0.3×rhr_norm(inverted) + 0.2×sleep_norm + 0.1×(1-strain_norm)
```

### HRV Status
- **Ready**: >1.1× 30-day baseline
- **Normal**: 0.9-1.1× baseline
- **Strained**: <0.9× baseline

### Strain (0-21)
TRIMP-based calculation from heart rate zone minutes:
- Zone 1 (50-60% maxHR): 1.0× multiplier
- Zone 2 (60-70%): 2.0×
- Zone 3 (70-80%): 3.0×
- Zone 4 (80-90%): 4.0×
- Zone 5 (90-100%): 5.0×

## Localization

Default language is Russian. English is also supported. Change in Settings → Language.

## Privacy Statement

- ✅ All data stored locally on your device
- ✅ No cloud synchronization by default
- ✅ Local Wi-Fi sync does not use internet
- ✅ Export files are AES-256 encrypted
- ✅ AI coach receives only aggregated daily metrics (if enabled)
- ❌ No analytics or tracking
- ❌ No third-party data sharing

## License

MIT License - see LICENSE file for details.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Run tests: `flutter test`
4. Submit a pull request

## Support

For issues and feature requests, please open a GitHub issue.
