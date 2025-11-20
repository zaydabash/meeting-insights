# Meeting Insights iOS App

SwiftUI iOS application for recording meetings and viewing insights.

## Setup

### Prerequisites

- Xcode 15.0 or later
- iOS 16.0+ deployment target
- macOS (for running Xcode)

### Creating the Xcode Project

1. **Open Xcode** and create a new project:
   - Choose "iOS" → "App"
   - Product Name: `MeetingInsights`
   - Interface: `SwiftUI`
   - Language: `Swift`
   - Storage: `None` (we'll use Keychain for tokens)

2. **Add the source files:**
   - Copy all files from this directory into your Xcode project
   - Make sure to add them to the target

3. **Configure Info.plist:**
   Add the following to your `Info.plist` (or use the Info tab in Xcode):
   ```xml
   <key>NSMicrophoneUsageDescription</key>
   <string>We need access to your microphone to record meetings.</string>
   ```

4. **Update API Base URL:**
   - Open `Config.swift`
   - Update `apiBaseURL` to match your backend:
   - For iOS Simulator: Use `http://localhost` with your configured port
   - For physical device: Use your Mac's IP address (e.g., `http://192.168.1.100:8000`)

5. **Configure Signing:**
   - Select your project in Xcode
   - Go to "Signing & Capabilities"
   - Select your development team
   - Xcode will automatically create a provisioning profile

### Project Structure

```
MeetingInsights/
├── MeetingInsightsApp.swift    # App entry point
├── Config.swift                # API configuration
├── Models/
│   ├── User.swift              # User and auth models
│   └── Meeting.swift           # Meeting, ActionItem, Decision models
├── Services/
│   ├── APIClient.swift         # HTTP client for API calls
│   └── AudioRecorder.swift     # Audio recording service
├── Utils/
│   └── KeychainHelper.swift    # Secure token storage
└── Views/
    ├── AuthView.swift          # Login/signup
    ├── MeetingListView.swift   # List of meetings
    ├── MeetingDetailView.swift # Meeting details
    └── RecordMeetingView.swift # Record/upload meeting
```

## Features

- **Authentication**: Email/password login and signup
- **Meeting List**: View all meetings with status and sentiment
- **Meeting Details**: View summary, action items, and decisions
- **Audio Recording**: Record meetings using device microphone
- **Upload**: Upload recordings to backend for processing
- **Offline Support**: Basic offline handling (recordings saved locally)

## Running the App

1. **Start the backend server** (see backend/README.md)

2. **Open the project in Xcode:**
   ```bash
   open MeetingInsights.xcodeproj
   ```

3. **Select a simulator or device** from the scheme menu

4. **Build and run** (⌘R)

## Testing

### Test Upload Endpoint First

Before recording meetings, test the upload endpoint:

1. Use the backend health check:
   ```bash
   curl -X POST "http://YOUR_API_URL/health/upload-test" \
     -F "file=@/path/to/test.mp3"
   ```

2. Verify the iOS app can connect to the backend by checking the console logs

### Recording a Meeting

1. Launch the app
2. Login or signup
3. Tap the "+" button to record
4. Tap "Record" to start recording
5. Tap "Stop" when done
6. Enter an optional title
7. Tap "Save & Analyze"
8. Wait for upload and processing
9. View the meeting in the list

## Troubleshooting

### Can't connect to backend

- **Simulator**: Use `http://localhost` with your configured port
- **Physical Device**: Use your Mac's IP address (find it in System Preferences → Network)
- Make sure backend is running and CORS is configured
- Check firewall settings

### Audio recording not working

- Check microphone permissions in Settings → Privacy → Microphone
- Verify Info.plist has `NSMicrophoneUsageDescription`
- Check console logs for errors

### Upload fails silently

- Check Xcode console for error messages
- Verify backend is running
- Check network connectivity
- Verify API base URL in Config.swift

## Development Notes

- Authentication tokens are stored securely in Keychain
- Audio files are saved in the app's Documents directory
- The app uses async/await for all network calls
- Upload progress is shown in the UI
- All API calls include logging for debugging

