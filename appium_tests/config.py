import os
import subprocess

# Appium server configuration
APPIUM_SERVER_URL = "http://localhost:4723"

# Path to the debug APK built by Flutter
# To compile the APK, run: flutter build apk --debug
APK_PATH = os.path.abspath(
    os.path.join(os.path.dirname(__file__), "..", "build", "app", "outputs", "flutter-apk", "app-debug.apk")
)

def get_connected_device_udid():
    """Queries adb to detect connected physical devices or emulators."""
    try:
        # Run 'adb devices' and parse output
        result = subprocess.run(["adb", "devices"], capture_output=True, text=True, check=True)
        lines = result.stdout.strip().split("\n")
        devices = []
        for line in lines[1:]:  # Skip the header line
            if not line.strip():
                continue
            parts = line.split()
            if len(parts) >= 2 and parts[1] == "device":
                devices.append(parts[0])
        return devices[0] if devices else None
    except Exception as e:
        print(f"[!] Warning: Failed to query adb devices: {e}")
        return None

# Auto-detect connected device
detected_udid = get_connected_device_udid()
if detected_udid:
    print(f"[+] Auto-detected active Android device/emulator: {detected_udid}")
else:
    print("[-] No connected Android devices detected via ADB. Defaulting to 'Android Emulator'.")

# Appium capabilities for Android E2E testing
CAPABILITIES = {
    "platformName": "Android",
    "automationName": "UiAutomator2",
    "deviceName": detected_udid if detected_udid else "Android Emulator",
    "app": APK_PATH,
    "noReset": True,         # Don't run 'pm clear' — blocked on Android 12+
    "fullReset": False,      # Don't uninstall/reinstall; just launch
    "forceAppLaunch": True,  # Forcefully restart the app on session startup
    "newCommandTimeout": 300,
    "autoGrantPermissions": True,
    # ── Modern Android (11+) compatibility ──────────────────────────────────
    # Prevents session failure when WRITE_SECURE_SETTINGS is blocked
    "ignoreHiddenApiPolicyError": True,
    # Skip logcat capture which may need elevated permissions
    "skipLogcatCapture": True,
    # Allow the session to proceed even if Appium Settings app ops fail
    # On Android 12+, WRITE_SECURE_SETTINGS is blocked — skip device init
    "skipDeviceInitialization": True,
    # Increase timeouts for slower physical devices
    "uiautomator2ServerInstallTimeout": 120000,
    "adbExecTimeout": 60000,
}

# If a specific UDID was found, specify it to route precisely to that device
if detected_udid:
    CAPABILITIES["udid"] = detected_udid

# Directories for test output artifacts
REPORTS_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), "reports"))
SCREENSHOTS_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), "screenshots"))

# Ensure the output directories exist
os.makedirs(REPORTS_DIR, exist_ok=True)
os.makedirs(SCREENSHOTS_DIR, exist_ok=True)

