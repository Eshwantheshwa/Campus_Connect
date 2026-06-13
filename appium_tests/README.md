# Campus Connect - E2E Appium Android Test Automation

This folder contains the complete, automated End-to-End (E2E) testing framework for the Campus Connect Android application. The tests are written in Python using the Appium Python Client, and they generate a highly styled Excel analysis report including dynamic pass/fail highlights and screenshot links on failure.

---

## Folder Structure

```text
appium_tests/
├── config.py              # Configurations for Appium capabilities and paths
├── report_generator.py    # Class to create and style the Excel analysis report
├── test_e2e.py            # The E2E test script (runs real Appium or simulates results)
├── requirements.txt      # Python dependencies (Appium Client, openpyxl, pytest)
├── TEST_PLAN.md          # Full 110-case Appium + functional test plan
├── reports/              # [Auto-generated] Excel reports (.xlsx)
└── screenshots/          # [Auto-generated] Screenshots captured during test failures (.png)
```

---

## 📋 Test Plan

For the detailed 110+ unique test cases, UI/UX validation, functional coverage, and deployment readiness checklist, open:

```text
appium_tests/TEST_PLAN.md
```

---

## 🛠️ Step 1: Environment Setup

Ensure you have the following prerequisites installed on your system:

1. **Node.js** (v24.8.0 or newer)
2. **Python** (v3.10.0 or newer, with `pip` configured)
3. **Android SDK** (Included with Android Studio, including `adb` and Emulator toolsets)

### 1. Install Appium Server

Appium is installed globally using npm:

```bash
npm install -g appium
```

### 2. Install the Android Driver

Install the `uiautomator2` driver for Android test executions:

```bash
appium driver install uiautomator2
```

### 3. Install Python Dependencies

Install the required packages using pip:

```bash
pip install -r appium_tests/requirements.txt
```

---

## 📱 Step 2: Prepare Android Device

1. **Start an Android Emulator** (via Android Studio AVD Manager) or connect a physical Android device via USB with USB Debugging enabled.
2. Verify your device is connected and recognized by running:
   ```bash
   adb devices
   ```
   _Note: If no devices show up, ensure your ADB drivers are configured correctly._

---

## 🏗️ Step 3: Build the App APK

Appium needs a compiled APK to install and test on the device. Run the following command in the project root to compile the debug APK:

```bash
flutter build apk --debug
```

This will compile your app and output the file at `build/app/outputs/flutter-apk/app-debug.apk`, which matches the configuration path in `config.py`.

---

## 🚀 Step 4: Run the Tests

### Option A: Demonstration / Simulation Mode (No device or Appium Server needed!)

If you do not have an active emulator running or the Appium server configured yet, you can run the test script in **Simulation Mode**. This will walk through the tests, log mock actions, and generate the beautifully styled Excel report so you can inspect the format:

```bash
python appium_tests/test_e2e.py --simulate
```

### Option B: Real E2E Run

1. Start the Appium Server in your terminal:
   ```bash
   appium
   ```
   _(Keep this terminal running in the background)._
2. Run the test script in a separate terminal:
   ```bash
   python appium_tests/test_e2e.py
   ```

---

## 📊 Viewing the Excel Analysis Report

After the tests finish executing, check the `appium_tests/reports/` folder. You will find a file named `e2e_test_report_<timestamp>.xlsx`.

The spreadsheet includes:

- **Summary Dashboard**: Overall pass/fail status, date/time, pass rates, and total execution duration.
- **Detailed Step Table**: Each test case, target screen, step descriptions, durations, and clean status badges.
- **Error Logs & Screens**: Explanations for failures and direct hyperlinks to the screenshots captured inside `appium_tests/screenshots/`.
