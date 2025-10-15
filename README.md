# Call Home

A lightweight iOS app that detects when you connect to your car (via CarPlay or Bluetooth) and reminds you to call important people.

## Features

- Automatic car connection detection via CarPlay/External Accessory
- Smart notifications with direct call actions in CarPlay
- Priority-based contact management
- 1-hour cooldown between notifications
- Tracks when you last called each contact
- Minimal battery usage

## Setup

1. Open Xcode and create a new iOS App project named "CallHome"
2. Set the bundle identifier (e.g., `com.yourname.CallHome`)
3. Copy all `.swift` files into your project
4. Replace the default `Info.plist` with the provided one
5. Enable the following capabilities in Xcode:
   - **External Accessory** (for CarPlay detection)
   - **Background Modes** > External Accessory Communication
6. Build and run on a physical device (CarPlay detection won't work in simulator)

## Required Frameworks

- SwiftUI
- ExternalAccessory
- UserNotifications
- Combine

## Usage

1. Launch the app and grant notification permissions
2. Add contacts with priorities (High/Medium/Low)
3. When you connect to your car, you'll receive a notification with quick-call buttons
4. Tap a name in the notification to call directly from CarPlay
5. The app tracks when you last called each person

## How It Works

- **Car Detection**: Monitors `EAAccessoryManager` for CarPlay/car audio accessories
- **Notifications**: Sends actionable notifications with top 3 priority contacts
- **Call Actions**: Direct tel:// URL schemes trigger phone calls
- **Storage**: Uses UserDefaults for lightweight contact persistence
- **Cooldown**: 1-hour minimum between notifications per drive session

## File Structure

```
CallHomeApp.swift          - App entry point
Models.swift               - Contact model & storage
CarConnectionManager.swift - CarPlay/Bluetooth detection
NotificationManager.swift  - Notification handling & call actions
ContentView.swift          - UI for contact management
Info.plist                 - Required permissions & protocols
```

## Notes

- Requires physical iOS device with CarPlay capability
- Test with your car's Bluetooth or CarPlay connection
- First notification permission request happens on launch
- Contact priorities determine notification order
- Phone calls are tracked automatically when initiated from notifications
