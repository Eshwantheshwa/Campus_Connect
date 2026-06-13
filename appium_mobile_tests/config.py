"""
╔══════════════════════════════════════════════════════════════════╗
║         CAMPUS CONNECT - APPIUM MOBILE TEST CONFIGURATION        ║
║         Android E2E Test Suite Configuration & Capabilities      ║
╚══════════════════════════════════════════════════════════════════╝
"""

import os
import subprocess

# ─── Appium Server ──────────────────────────────────────────────────────────
APPIUM_SERVER_URL = "http://localhost:4723"

# ─── APK Path (Flutter Debug Build) ─────────────────────────────────────────
APK_PATH = os.path.abspath(
    os.path.join(
        os.path.dirname(__file__),
        "..",
        "build",
        "app",
        "outputs",
        "flutter-apk",
        "app-debug.apk"
    )
)

# ─── App Package (Flutter default) ──────────────────────────────────────────
APP_PACKAGE = "com.example.campus_connect"
APP_ACTIVITY = "com.example.campus_connect.MainActivity"

# ─── Test Credentials ────────────────────────────────────────────────────────
TEST_CREDENTIALS = {
    "student": {
        "email": "test_student@campus.edu",
        "password": "password123"
    },
    "organizer": {
        "email": "organizer@campus.edu",
        "password": "password123"
    },
    "admin": {
        "email": "admin@campus.edu",
        "password": "password123"
    }
}


def get_connected_device_udid():
    """
    Queries ADB to detect connected physical Android devices or emulators.
    Returns the UDID of the first detected device, or None if not found.
    """
    try:
        result = subprocess.run(
            ["adb", "devices"],
            capture_output=True,
            text=True,
            check=True,
            timeout=10
        )
        lines = result.stdout.strip().split("\n")
        devices = []
        for line in lines[1:]:  # Skip the header line "List of devices attached"
            if not line.strip():
                continue
            parts = line.split()
            if len(parts) >= 2 and parts[1] == "device":
                devices.append(parts[0])
        return devices[0] if devices else None
    except FileNotFoundError:
        print("[!] WARNING: 'adb' command not found. Ensure Android SDK platform-tools are in PATH.")
        return None
    except subprocess.TimeoutExpired:
        print("[!] WARNING: ADB device query timed out.")
        return None
    except Exception as e:
        print(f"[!] WARNING: Failed to query ADB devices: {e}")
        return None


# ─── Auto-detect Device ───────────────────────────────────────────────────────
detected_udid = get_connected_device_udid()
if detected_udid:
    print(f"[+] Auto-detected Android device/emulator: {detected_udid}")
else:
    print("[!] No connected Android devices detected via ADB. Defaulting to 'Android Emulator'.")

# ─── UiAutomator2 Capabilities ───────────────────────────────────────────────
CAPABILITIES = {
    # Platform
    "platformName": "Android",
    "automationName": "UiAutomator2",
    "deviceName": detected_udid if detected_udid else "Android Emulator",
    "app": APK_PATH,

    # App management
    "noReset": True,             # Don't run 'pm clear' — blocked on Android 12+
    "fullReset": False,          # Don't uninstall/reinstall the app
    "forceAppLaunch": True,      # Forcefully restart the app on session startup
    "autoGrantPermissions": True, # Auto-grant all runtime permissions

    # Session timeouts
    "newCommandTimeout": 300,
    "uiautomator2ServerInstallTimeout": 120000,
    "adbExecTimeout": 60000,

    # Android 11+ compatibility
    "ignoreHiddenApiPolicyError": True,   # Prevents session failure on restricted APIs
    "skipLogcatCapture": True,            # Skip logcat capture (elevated permissions needed)
    "skipDeviceInitialization": True,     # Skip device init on Android 12+ (WRITE_SECURE_SETTINGS blocked)

    # Flutter-specific tweaks
    "ensureWebviewsHavePages": True,
    "nativeWebScreenshot": True,
}

# Add UDID if a specific device was found
if detected_udid:
    CAPABILITIES["udid"] = detected_udid

# ─── Output Directories ──────────────────────────────────────────────────────
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
REPORTS_DIR = os.path.join(BASE_DIR, "reports")
SCREENSHOTS_DIR = os.path.join(BASE_DIR, "screenshots")
LOGS_DIR = os.path.join(BASE_DIR, "logs")

# Ensure all output directories exist
for _dir in [REPORTS_DIR, SCREENSHOTS_DIR, LOGS_DIR]:
    os.makedirs(_dir, exist_ok=True)

# ─── Test Timeouts (seconds) ─────────────────────────────────────────────────
ELEMENT_WAIT_TIMEOUT = 10       # General element wait
NAVIGATION_WAIT_TIMEOUT = 15    # Wait after navigation actions
LOGIN_WAIT_TIMEOUT = 20         # Wait after login operations
ANIMATION_WAIT = 1.5            # Wait for animations to complete
