#!/bin/bash
set -e

# Setup and deploy script for MotoGo App on Waydroid

WAYDROID_IP="192.168.240.112"
WAYDROID_PORT="5555"
DEVICE_TARGET="${WAYDROID_IP}:${WAYDROID_PORT}"
PACKAGE_NAME="com.example.motogo_app"
ACTIVITY_NAME=".MainActivity"

echo "=== 1. Checking ADB Connection to Waydroid ==="
if ! adb devices | grep -q "$DEVICE_TARGET"; then
    echo "Connecting to Waydroid at $DEVICE_TARGET..."
    adb connect "$DEVICE_TARGET" || echo "Warning: Connection failed, trying to continue anyway."
fi

# Ensure device is ready
adb -s "$DEVICE_TARGET" wait-for-device

# (Incremental builds only - run "flutter clean" manually if needed)

echo "=== 4. Building the Application (Fat Debug APK) ==="
# Building a debug APK will generate a fat APK containing support for armeabi-v7a, arm64-v8a, and x86_64.
# We also disable Impeller in the build/run options if needed.
flutter build apk --debug

echo "=== 5. Uninstalling existing app on Waydroid (to avoid cache/signature conflicts) ==="
adb -s "$DEVICE_TARGET" uninstall "$PACKAGE_NAME" || echo "No previous installation found."

echo "=== 6. Installing the new APK onto Waydroid ==="
APK_PATH="build/app/outputs/flutter-apk/app-debug.apk"
if [ ! -f "$APK_PATH" ]; then
    echo "Error: Built APK not found at $APK_PATH"
    exit 1
fi
adb -s "$DEVICE_TARGET" install -r "$APK_PATH"

echo "=== 7. Starting the application on Waydroid ==="
adb -s "$DEVICE_TARGET" shell am start -n "${PACKAGE_NAME}/${ACTIVITY_NAME}"

echo "=== 8. Monitoring startup logs for 10 seconds ==="
# Clear logcat first to get fresh logs
adb -s "$DEVICE_TARGET" logcat -c
sleep 2
# Start app again to capture the very beginning of the launch
adb -s "$DEVICE_TARGET" shell am force-stop "$PACKAGE_NAME"
adb -s "$DEVICE_TARGET" shell am start -n "${PACKAGE_NAME}/${ACTIVITY_NAME}"

# Print logcat output for 10 seconds to verify it launched successfully
timeout 10 adb -s "$DEVICE_TARGET" logcat *:I | grep -iE "flutter|motogo|fatal|crash|SIGSEGV|exception|error" || true

echo "=== Setup, build, and deploy complete! ==="
