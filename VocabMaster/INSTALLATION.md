# VocabMaster Installation Guide

## Prerequisites

Before you begin, ensure you have:
- A Mac running macOS 13.0 (Ventura) or later
- Xcode 15.0 or later installed from the Mac App Store
- An Apple Developer account (free or paid) for device testing
- An iOS device running iOS 17.0 or later (optional, for device testing)

## Installation Steps

### 1. Clone the Repository

```bash
git clone https://github.com/yourusername/VocabMaster.git
cd VocabMaster
```

### 2. Open in Xcode

```bash
open VocabMaster.xcodeproj
```

Alternatively, you can:
- Launch Xcode
- Select "Open a project or file"
- Navigate to the `VocabMaster.xcodeproj` file
- Click "Open"

### 3. Configure Code Signing

1. In Xcode, select the VocabMaster project in the navigator
2. Select the VocabMaster target
3. Go to the "Signing & Capabilities" tab
4. Select your team from the "Team" dropdown
   - If you don't have a team, click "Add Account" and sign in with your Apple ID
5. Xcode will automatically manage signing for you

### 4. Select a Simulator or Device

1. In the Xcode toolbar, click the device/simulator selector (next to the scheme selector)
2. Choose either:
   - A simulator (e.g., "iPhone 15 Pro")
   - Your connected iOS device (if available)

### 5. Build and Run

1. Press `⌘+R` or click the "Run" button (play icon) in the toolbar
2. Wait for the build to complete
3. The app will launch automatically on your selected simulator/device

## First Launch Setup

When you first launch VocabMaster:

1. **Notification Permission**: The app will request permission to send notifications
   - Tap "Allow" to enable daily reminders and review alerts
   - You can change this later in Settings

2. **Camera Permission**: When you first use the Camera tab
   - Tap "Allow" to enable text scanning from photos
   - Required for OCR word extraction feature

3. **Photo Library Permission**: When selecting images from library
   - Tap "Allow Access to All Photos" or "Select Photos"
   - Required to scan words from existing images

## Troubleshooting

### Build Errors

**"No such module 'SwiftUI'"**
- Ensure you're using Xcode 15.0 or later
- Check that your deployment target is iOS 17.0 or later

**"Failed to prepare device for development"**
- Make sure your iOS device is unlocked
- Try disconnecting and reconnecting your device
- Restart Xcode

**Code signing issues**
- Verify you're logged into Xcode with your Apple ID
- Check that "Automatically manage signing" is enabled
- Try cleaning the build folder (⌘+Shift+K) and rebuilding

### Runtime Issues

**App crashes on launch**
- Check the Xcode console for error messages
- Try resetting the simulator (Device → Erase All Content and Settings)
- Clean build folder and rebuild

**Camera not working**
- Ensure you've granted camera permission
- Check that you're running on a real device (simulators don't have cameras)
- For simulator testing, use "Choose from Library" instead

**Notifications not appearing**
- Verify notification permissions in iOS Settings → VocabMaster
- Check that "Daily Reminder" is enabled in the app's Settings tab
- Ensure your device is not in Do Not Disturb mode

## Development Tips

### Running on Simulator

**Advantages:**
- No device required
- Fast deployment
- Easy debugging
- Multiple device sizes available

**Limitations:**
- No camera access (use photo library instead)
- Different performance characteristics
- Some hardware features unavailable

### Running on Device

**Advantages:**
- Real-world performance testing
- Full camera and sensor access
- Actual network conditions
- Accurate battery usage

**Requirements:**
- iOS device with iOS 17.0+
- USB connection or wireless pairing
- Developer account (free or paid)

### Database Inspection

To inspect the Core Data database:

1. Run the app in simulator
2. Print the database file location:
```swift
print(NSPersistentContainer.defaultDirectoryURL())
```
3. Use a SQLite browser tool to inspect the database

### Debugging OCR

To test OCR without a camera:
1. Use the simulator
2. Add test images to the simulator's photo library
3. Use "Choose from Library" in the Camera tab

## Optional: Xcode Keyboard Shortcuts

- `⌘+R`: Build and run
- `⌘+B`: Build only
- `⌘+.`: Stop running
- `⌘+Shift+K`: Clean build folder
- `⌘+Shift+O`: Quick open file
- `⌘+/`: Toggle comment
- `⌘+[` / `⌘+]`: Decrease/increase indent

## Next Steps

After successful installation:
1. Create your first word book
2. Add some words manually
3. Try the OCR feature with a photo
4. Take a quiz to test the review system
5. Enable daily reminders in Settings

## Getting Help

If you encounter issues:
1. Check the console output in Xcode
2. Review the troubleshooting section above
3. Search existing GitHub issues
4. Create a new issue with:
   - Xcode version
   - iOS version
   - Steps to reproduce
   - Error messages or screenshots

Happy learning!
