# iOS App Setup Guide

## Prerequisites

- Xcode 15.0 or later
- macOS (for running Xcode)
- Apple Developer Account (for device testing, optional for simulator)

## Step 1: Create Xcode Project

1. **Open Xcode** and select "Create a new Xcode project"

2. **Choose template:**
   - Platform: **iOS**
   - Template: **App**
   - Click "Next"

3. **Configure project:**
   - Product Name: `MeetingInsights`
   - Team: Select your development team (or "None" for simulator only)
   - Organization Identifier: `com.yourname` (or your preferred identifier)
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Storage: **None** (we use Keychain for tokens)
   - Click "Next"

4. **Save location:**
   - Navigate to `/Users/zaydbashir/meeting-insights/ios-app/`
   - **IMPORTANT:** Uncheck "Create Git repository" if you want to use the monorepo git
   - Click "Create"

## Step 2: Add Source Files

After creating the project, you need to add the existing Swift files:

1. **Delete the default files:**
   - Delete `ContentView.swift` (if it exists)
   - Delete `MeetingInsightsApp.swift` (we have our own)

2. **Add existing files:**
   - Right-click on the project navigator
   - Select "Add Files to MeetingInsights..."
   - Navigate to `ios-app/MeetingInsights/`
   - Select all folders: `Models/`, `Services/`, `Utils/`, `Views/`
   - Select `Config.swift` and `MeetingInsightsApp.swift`
   - Make sure "Copy items if needed" is **unchecked** (files are already in place)
   - Make sure "Create groups" is selected
   - Click "Add"

3. **Set the entry point:**
   - In project settings, go to "Info" tab
   - Set "Main storyboard file base name" to empty (or delete it)
   - In "Build Settings", search for "Main Storyboard" and remove it
   - The app entry point is `MeetingInsightsApp.swift` with `@main`

## Step 3: Configure Info.plist

Add microphone permission:

1. Select the project in navigator
2. Select the target "MeetingInsights"
3. Go to "Info" tab
4. Click "+" to add a new key
5. Add: `Privacy - Microphone Usage Description`
6. Value: `We need access to your microphone to record meetings.`

Or manually edit `Info.plist`:
```xml
<key>NSMicrophoneUsageDescription</key>
<string>We need access to your microphone to record meetings.</string>
```

## Step 4: Configure Signing

1. **Select the project** in navigator
2. **Select the target** "MeetingInsights"
3. **Go to "Signing & Capabilities" tab**
4. **Check "Automatically manage signing"**
5. **Select your Team** from the dropdown
   - If you don't have a team, you can still run on simulator
   - For physical device, you'll need an Apple Developer account

## Step 5: Update API Configuration

The `Config.swift` file needs to be configured with your backend URL.

**For iOS Simulator:**
- Use `http://localhost` with your configured port

**For Physical Device:**
- Find your Mac's IP address:
  ```bash
  ifconfig | grep "inet " | grep -v 127.0.0.1
  ```
- Update `Config.swift`:
  ```swift
  static let apiBaseURL = "http://192.168.1.XXX:8000"  // Your Mac's IP and port
  ```
- Make sure your Mac's firewall allows connections on the configured port

## Step 6: Build and Run

1. **Select a simulator** from the device menu (e.g., "iPhone 15 Pro")
2. **Click the Run button** (⌘R) or press F5
3. **First build** may take a few minutes

## Step 7: Test the App

1. **Launch the app** in simulator
2. **Sign up** with a new account or **login** with:
   - Email: `finaltest@example.com`
   - Password: `test123`
3. **Record a meeting:**
   - Tap the "+" button
   - Tap "Record"
   - Speak for a few seconds
   - Tap "Stop"
   - Enter a title (optional)
   - Tap "Save & Analyze"
4. **View meetings** in the list
5. **Tap a meeting** to see details

## Troubleshooting

### Build Errors

**"Cannot find 'APIClient' in scope"**
- Make sure all files are added to the target
- Check that `APIClient.swift` is in the "MeetingInsights" target

**"No such module 'Foundation'"**
- This shouldn't happen, but try: Product → Clean Build Folder (⇧⌘K)

### Runtime Errors

**"Could not connect to server"**
- Check that backend is running
- For physical device, verify IP address and firewall settings
- Check Xcode console for detailed error messages

**"Microphone permission denied"**
- Go to Settings → Privacy → Microphone
- Enable for MeetingInsights app

### Network Issues

**Simulator can't reach backend**
- Make sure backend is running
- Verify the API URL in Config.swift matches your backend configuration

**Physical device can't reach backend**
- Verify Mac and device are on same WiFi network
- Check Mac firewall settings
- Try accessing `http://[MAC_IP]:8001` from device browser first

## Project Structure

```
MeetingInsights/
├── MeetingInsightsApp.swift    # App entry point
├── Config.swift                # API configuration
├── Models/
│   ├── User.swift
│   └── Meeting.swift
├── Services/
│   ├── APIClient.swift
│   └── AudioRecorder.swift
├── Utils/
│   └── KeychainHelper.swift
└── Views/
    ├── AuthView.swift
    ├── MeetingListView.swift
    ├── MeetingDetailView.swift
    └── RecordMeetingView.swift
```

## Next Steps

1. Create Xcode project
2. Add source files
3. Configure Info.plist
4. Set up signing
5. Build and run
6. Test authentication
7. Test recording and upload
8. Test meeting list and details

## Development Tips

- **View logs:** Use Xcode's console (bottom panel) to see API requests/responses
- **Debug networking:** Check the console for API request logs
- **Test upload:** Use the `/health/upload-test` endpoint first to verify connectivity
- **Simulator limitations:** Audio recording works, but quality may differ from device

