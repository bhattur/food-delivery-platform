# macOS / Xcode Handoff

This project can be prepared on Linux, but final iOS packaging and App Store submission must be done on macOS.

## Required inputs

- Apple Developer Program account
- App Store Connect access
- unique bundle IDs
- app icons and launch assets
- privacy policy URL
- support URL
- Firebase project
- Google Maps iOS API key
- payment provider production keys

## macOS setup

1. Install the latest Xcode compatible with your target iOS SDK.
2. Install Flutter stable on macOS.
3. Run `flutter doctor` and resolve all iOS toolchain issues.
4. Open `ios/Runner.xcworkspace` in Xcode for each Flutter app.

## Signing

1. Create bundle IDs in Apple Developer.
2. Enable capabilities:
   - Push Notifications
   - Background Modes
   - Associated Domains if used
   - Maps if provider-specific setup needs it
3. Create signing certificates.
4. Create provisioning profiles for:
   - development
   - TestFlight / App Store distribution

## Firebase / APNs

1. Create iOS app entries in Firebase.
2. Download `GoogleService-Info.plist`.
3. Add APNs auth key in Firebase console.
4. Place the plist into each Flutter iOS target.

## Build

1. `flutter pub get`
2. `flutter build ios --release`
3. Open Xcode and archive from Organizer
4. Validate archive
5. Upload to App Store Connect / TestFlight

## App Store Connect

1. Create app entries for customer and delivery partner apps.
2. Add screenshots for all required device sizes.
3. Complete App Privacy questionnaire.
4. Provide:
   - app description
   - keywords
   - support URL
   - marketing URL if available
   - review notes
   - demo credentials

## Release checklist

- account deletion flow present
- privacy policy linked in app and listing
- test cards removed from production build
- crash reporting enabled
- analytics consent flow implemented where required
- notification prompts timed correctly
- location permission copy explains delivery tracking need

