# HUDrive

An iPhone app that turns the phone into a windshield heads-up display. Place the phone on the
dashboard and the mirrored screen reflects off the windshield, showing turn-by-turn directions
in your line of sight.

## Features

- Mirror mode during navigation, so the reflection reads correctly
- Turn-by-turn navigation on Apple Maps (MapKit) with automatic rerouting
- Spoken guidance
- Large speed readout when no route is active
- Locks to landscape while navigating and keeps the screen on

## Stack

SwiftUI and MapKit. Deployment target iOS 26.2, bundle ID `com.willstechsupport.HUDrive`.

## Building

Open `HUDrive.xcodeproj` in Xcode on a Mac and run the `HUDrive` scheme. Location permission
is required.

## Layout

| Path | What it is |
| --- | --- |
| `HUDrive/Services/` | Location, navigation, orientation and voice guidance |
| `HUDrive/Views/` | Search, map, navigation banner and drive screens |
| `HUDriveTests/`, `HUDriveUITests/` | Tests |
| `docs/AppStore_Submission.md` | App Store listing copy |
| `docs/privacy_policy.html` | Privacy policy |
