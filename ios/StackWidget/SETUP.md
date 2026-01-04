# StackWidget Xcode Setup Guide

This guide walks you through adding the StackWidget extension to the Xcode project.

## Prerequisites

The Swift source files have already been created in `ios/StackWidget/`:
- `Models/VerseData.swift` - Data model with App Group access
- `Models/VerseEntry.swift` - Timeline entry model
- `Providers/VerseTimelineProvider.swift` - Timeline generation
- `Views/SmallVerseView.swift` - Small widget layout
- `Views/MediumVerseView.swift` - Medium widget layout
- `Views/LargeVerseView.swift` - Large widget layout
- `Views/LockScreenVerseView.swift` - Lock screen widget (iOS 16+)
- `StackWidget.swift` - Main widget definition
- `StackWidgetBundle.swift` - Widget bundle entry point
- `Info.plist` - Extension configuration
- `StackWidget.entitlements` - Debug entitlements
- `StackWidgetRelease.entitlements` - Release entitlements

## Step 1: Create Widget Extension Target

1. Open `ios/Runner.xcworkspace` in Xcode
2. Select the **Runner** project in the navigator
3. Go to **File → New → Target**
4. Select **Widget Extension** and click **Next**
5. Configure:
   - **Product Name**: `StackWidget`
   - **Team**: Select your team
   - **Bundle Identifier**: `me.remem.app.StackWidget`
   - **Include Configuration App Intent**: ❌ **Unchecked**
   - **Include Live Activity**: ❌ **Unchecked**
   - **Include Control**: ❌ **Unchecked** (Xcode 16+)
6. Click **Finish**
7. When prompted "Activate StackWidget scheme?", click **Cancel** (we'll use Runner scheme)

## Step 2: Add Supporting Files to Target

Xcode created `StackWidget.swift` and `StackWidgetBundle.swift` with default template code.
These have been replaced with our implementation. Now add the supporting files to the target:

**Method A: Using File Inspector (Recommended)**

1. In Finder, verify these folders exist in `ios/StackWidget/`:
   - `Models/` (contains VerseData.swift, VerseEntry.swift)
   - `Providers/` (contains VerseTimelineProvider.swift)
   - `Views/` (contains 4 view files)

2. In Xcode, if these folders already appear under StackWidgetExtension:
   - Select each `.swift` file
   - Open File Inspector (⌘⌥1, right sidebar)
   - Under **Target Membership**, check ✅ **StackWidgetExtension**

3. If folders don't appear, drag them from Finder into the StackWidgetExtension group:
   - When prompted, select **"Create groups"**
   - **Uncheck** "Copy items if needed"
   - **Targets**: Check only ✅ **StackWidgetExtension**

**Verify all files are in the target:**
   - Select **StackWidgetExtension** target → **Build Phases** → **Compile Sources**
   - Should contain 9 Swift files:
     - `StackWidget.swift`
     - `StackWidgetBundle.swift`
     - `VerseData.swift`
     - `VerseEntry.swift`
     - `VerseTimelineProvider.swift`
     - `SmallVerseView.swift`
     - `MediumVerseView.swift`
     - `LargeVerseView.swift`
     - `LockScreenVerseView.swift`

## Step 3: Configure App Groups

1. Select the **Runner** project in the navigator
2. Select the **StackWidgetExtension** target
3. Go to **Signing & Capabilities** tab
4. Click **+ Capability** → **App Groups**
5. Click the **+** button and add: `group.me.remem.app`
   - Or check the existing one if it appears

## Step 4: Verify Entitlements

Xcode creates entitlements files automatically. After Step 3, verify:

1. In **Build Settings** for **StackWidgetExtension** target:
   - Search for "Code Signing Entitlements"
   - Should show `StackWidgetExtension/StackWidgetExtension.entitlements` (Debug)
   - Should show `StackWidgetExtension/StackWidgetExtensionRelease.entitlements` (Release)

2. In **Signing & Capabilities**, verify App Groups shows `group.me.remem.app`

## Step 5: Configure Build Settings

1. Select the **StackWidgetExtension** target
2. In **Build Settings**:
   - **iOS Deployment Target**: `14.0` (match main app)
   - **Swift Language Version**: `5.0`
   - **PRODUCT_BUNDLE_IDENTIFIER**: `me.remem.app.StackWidget`

3. In **General**:
   - **Display Name**: `Remember Me`
   - **Bundle Identifier**: `me.remem.app.StackWidget`
   - **Version**: Should match main app (uses FLUTTER_BUILD_NAME)
   - **Build**: Should match main app (uses FLUTTER_BUILD_NUMBER)

## Step 6: Add to Embed Extensions

1. Select the **Runner** target
2. Go to **Build Phases**
3. Expand **Embed Foundation Extensions** (or **Embed App Extensions**)
4. Verify **StackWidget.appex** is listed
   - If not, click **+** and add it

## Step 7: Configure Scheme

1. Go to **Product → Scheme → Edit Scheme**
2. Select **Runner** scheme
3. Go to **Build** → **Build**
4. Ensure **StackWidgetExtension** is in the list with ✅ for all columns
   - If not, click **+** and add it

## Step 8: Signing Configuration

For each build configuration (Debug/Release/Profile):

1. Select **StackWidgetExtension** target → **Signing & Capabilities**
2. Enable **Automatically manage signing** (recommended for development)
3. Select your **Team**
4. Xcode will create/select a provisioning profile

For App Store distribution, you'll need:
- A separate App ID: `me.remem.app.StackWidget`
- A provisioning profile for the widget extension

## Step 9: Test the Widget

1. Build and run the app on a device/simulator
2. Go to Home Screen → Long press → Edit Home Screen
3. Tap **+** button (top left)
4. Search for "Remember Me" or scroll to find it
5. Select widget size and add to home screen

## Troubleshooting

### Widget not appearing in gallery
- Ensure StackWidgetExtension target builds successfully
- Check that bundle ID is `me.remem.app.StackWidget`
- Verify the widget extension is embedded in the app

### "No such module 'WidgetKit'"
- Ensure iOS Deployment Target is 14.0 or higher
- Clean build folder (Cmd+Shift+K) and rebuild

### Data not showing
- Verify App Group ID matches exactly: `group.me.remem.app`
- Check that Flutter app has saved widget data
- Use `print()` statements in VerseData.swift to debug

### Deep links not working
- Verify Universal Links are configured in Runner entitlements
- Test URL scheme: `https://web.remem.me/verses/123`
