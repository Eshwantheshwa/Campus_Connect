"""
Campus Connect - Full E2E Appium Test Launcher
Starts the Appium server, waits for it to be ready,
then runs the E2E test suite on the connected Android device.
"""
import os
import sys
import time
import subprocess
import threading

# ─── Config ────────────────────────────────────────────────────────────────
APPIUM_PORT  = 4723
APPIUM_HOST  = f"http://localhost:{APPIUM_PORT}"
APPIUM_LOG   = os.path.join(os.path.dirname(__file__), "appium_server.log")
WAIT_TIMEOUT = 60   # seconds to wait for Appium to be ready
POLL_INTERVAL = 2   # seconds between readiness checks

# Android SDK - set explicitly so Appium can find ADB tools
ANDROID_SDK_PATH = r"C:\Users\eshwa\AppData\Local\Android\Sdk"

# ─── Helpers ───────────────────────────────────────────────────────────────
def find_appium():
    """Return full path to appium.cmd / appium executable."""
    candidates = [
        r"C:\Users\eshwa\AppData\Roaming\npm\appium.cmd",
        r"C:\Users\eshwa\AppData\Roaming\npm\appium",
        "appium.cmd",
        "appium",
    ]
    for c in candidates:
        if os.path.isfile(c):
            return c
    # try where.exe
    try:
        out = subprocess.check_output(["where.exe", "appium"], text=True).strip().splitlines()
        for line in out:
            if os.path.isfile(line.strip()):
                return line.strip()
    except Exception:
        pass
    return None


def wait_for_appium():
    """Poll localhost:4723/status until Appium responds. Return True on success."""
    try:
        import urllib.request, urllib.error
    except ImportError:
        return False

    deadline = time.time() + WAIT_TIMEOUT
    while time.time() < deadline:
        try:
            with urllib.request.urlopen(f"{APPIUM_HOST}/status", timeout=3) as resp:
                if resp.status == 200:
                    return True
        except Exception:
            pass
        print(f"    Waiting for Appium on port {APPIUM_PORT}...")
        time.sleep(POLL_INTERVAL)
    return False


def stream_log(path):
    """Stream appium_server.log to stdout in a background thread."""
    def _tail():
        try:
            with open(path, "r", errors="replace") as f:
                f.seek(0, 2)            # jump to end
                while True:
                    line = f.readline()
                    if line:
                        print(f"  [APPIUM] {line.rstrip()}")
                    else:
                        time.sleep(0.3)
        except Exception:
            pass
    t = threading.Thread(target=_tail, daemon=True)
    t.start()


# ─── Main ──────────────────────────────────────────────────────────────────
def main():
    print("=" * 60)
    print("  CAMPUS CONNECT - APPIUM DEVICE TEST LAUNCHER")
    print("=" * 60)

    # 1. Find Appium
    appium_bin = find_appium()
    if not appium_bin:
        print("[ERROR] Appium executable not found. Make sure you ran:")
        print("        npm install -g appium")
        sys.exit(1)
    print(f"[+] Found Appium: {appium_bin}")

    # 2. Build environment with Android SDK paths injected
    sdk_env = os.environ.copy()
    sdk_env["ANDROID_HOME"]     = ANDROID_SDK_PATH
    sdk_env["ANDROID_SDK_ROOT"] = ANDROID_SDK_PATH
    # Add platform-tools to PATH so adb is always reachable
    platform_tools = os.path.join(ANDROID_SDK_PATH, "platform-tools")
    if platform_tools not in sdk_env.get("PATH", ""):
        sdk_env["PATH"] = platform_tools + os.pathsep + sdk_env.get("PATH", "")

    # 3. Start Appium server as a subprocess
    print(f"[+] Starting Appium server (log -> {APPIUM_LOG}) ...")
    with open(APPIUM_LOG, "w") as log_fh:
        appium_proc = subprocess.Popen(
            [appium_bin, "--relaxed-security",
             "--base-path", "/", "--port", str(APPIUM_PORT)],
            stdout=log_fh,
            stderr=log_fh,
            env=sdk_env,
            creationflags=subprocess.CREATE_NEW_PROCESS_GROUP,
        )
    time.sleep(2)

    # Tail the log so we see what Appium prints
    stream_log(APPIUM_LOG)

    # 3. Wait for Appium to be ready
    print(f"[+] Waiting up to {WAIT_TIMEOUT}s for Appium to be ready...")
    if not wait_for_appium():
        print("[ERROR] Appium did not respond within timeout.")
        print("        Check appium_tests/appium_server.log for details.")
        appium_proc.terminate()
        sys.exit(1)
    print("[+] Appium server is READY on port 4723!")

    # 4. Run the real E2E test suite
    print("\n[+] Launching E2E test suite on connected device...\n")
    script = os.path.join(os.path.dirname(__file__), "test_e2e.py")
    result = subprocess.run(
        [sys.executable, script],
        cwd=os.path.dirname(__file__),
        env=sdk_env,
    )

    # 5. Shut down Appium
    print("\n[+] Stopping Appium server...")
    appium_proc.terminate()
    try:
        appium_proc.wait(timeout=10)
    except subprocess.TimeoutExpired:
        appium_proc.kill()

    print("[+] Done! Check appium_tests/reports/ for the Excel report.")
    sys.exit(result.returncode)


if __name__ == "__main__":
    main()
