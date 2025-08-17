#!/bin/bash

echo "=== Testing Date Synchronization Fix ==="
echo "This test will verify that date updates complete before verse lookup"
echo ""

# Save current date for restoration
CURRENT_DATE=$(date +%m%d%H%M%Y.%S)
echo "Current date: $CURRENT_DATE"

# Ensure we have root access
echo "1. Getting root access..."
adb root
sleep 2

# Disable automatic time
echo "2. Disabling automatic time..."
adb shell settings put global auto_time 0
adb shell settings put global auto_time_zone 0
sleep 1

# Clear logs
echo "3. Clearing logs..."
adb logcat -c

# Start logging
echo "4. Starting log capture..."
adb logcat > date_fix_test.log &
LOGCAT_PID=$!

# Set date to Aug 17 (verse 710332058001763 is KNOWN)
echo "5. Setting date to Aug 17 (verse is KNOWN, due tomorrow)..."
adb shell date 081718002025.00
sleep 2

# Launch app normally
echo "6. Launching app..."
adb shell am start -n me.remem.app/.MainActivity
sleep 3

# Send to background
echo "7. Sending app to background..."
adb shell am start -a android.intent.action.MAIN -c android.intent.category.HOME
sleep 2

# Change date to Aug 18 (verse becomes DUE)
echo "8. Changing date to Aug 18 (verse becomes DUE)..."
adb shell date 081808002025.00
adb shell am broadcast -a android.intent.action.TIME_SET
sleep 2

# Launch from widget
echo "9. Simulating widget click..."
adb shell am start -a es.antonborri.home_widget.action.LAUNCH -d "app://remem.me/verses/710332058001763" -n me.remem.app/.MainActivity
sleep 5

# Stop logging
echo "10. Stopping log capture..."
kill $LOGCAT_PID

# Restore date
echo "11. Restoring original date..."
adb shell date $CURRENT_DATE
adb shell am broadcast -a android.intent.action.TIME_SET
adb shell settings put global auto_time 1
adb shell settings put global auto_time_zone 1
adb unroot

echo ""
echo "=== Test Complete ==="
echo ""
echo "Check the results with:"
echo "grep -E '(Updating date before widget|DateChanged|Looking for verse|Found verse|box: VerseBox)' date_fix_test.log | grep -E '08:00:0[0-9]'"
echo ""
echo "Expected: DateChanged should occur BEFORE 'Looking for verse'"