# Campus Connect — Appium Mobile Test Suite README

## 📱 Overview

Complete end-to-end Appium test automation suite for the **Campus Connect** Android mobile application (Flutter).

**Total Tests:** 104 test cases across 13 modules  
**Framework:** Appium v2 + UiAutomator2  
**Report:** Multi-sheet Excel analysis report  
**Platform:** Android (Physical Device or Emulator)

---

## 📂 Folder Structure

```
appium_mobile_tests/
├── run_tests.py          ← 🚀 MAIN ENTRY POINT - Run this
├── config.py             ← Appium capabilities & settings
├── helpers.py            ← Shared utility functions (find, click, navigate)
├── test_data.py          ← Complete test case catalog (all 104 test definitions)
├── test_suite.py         ← Appium test implementations + test registry
├── excel_report.py       ← Advanced Excel report generator (5 sheets)
├── requirements.txt      ← Python dependencies
├── reports/              ← 📊 Excel reports saved here (auto-created)
├── screenshots/          ← 📸 Failure screenshots saved here (auto-created)
└── logs/                 ← 📝 Log files directory (auto-created)
```

---

## 🛠️ Prerequisites

### 1. Node.js & Appium v2
```bash
npm install -g appium
appium driver install uiautomator2
```

### 2. Android SDK
- Install Android Studio or Android command-line tools
- Ensure `adb` is in your PATH: `adb devices`

### 3. Python Environment
```bash
pip install -r requirements.txt
```

### 4. Flutter Debug APK
Build from the project root:
```bash
flutter build apk --debug
```
The APK will be at: `build/app/outputs/flutter-apk/app-debug.apk`

### 5. Connect Android Device / Emulator
```bash
adb devices        # Verify device is connected
adb shell svc wifi  # Check Wi-Fi (needed for Firebase)
```

---

## 🚀 Running Tests

### Full Test Run (Real Device)
```bash
cd appium_mobile_tests
appium server --port 4723 &   # Start Appium server (separate terminal)
python run_tests.py
```

### Simulation Mode (No Device Needed)
```bash
python run_tests.py --simulate
```

### Run Single Module
```bash
python run_tests.py --module auth           # Authentication tests only
python run_tests.py --module feed           # Event Feed tests only
python run_tests.py --module ui             # UI/Navigation tests only
python run_tests.py --module security       # Security tests only
```

### Auto-Open Report After Run
```bash
python run_tests.py --simulate --open-report
```

### Custom Report Output Path
```bash
python run_tests.py --output C:\Reports\my_report.xlsx
```

---

## 📊 Excel Report Sheets

The generated Excel report (`reports/CampusConnect_Appium_Report_*.xlsx`) contains **5 sheets**:

| Sheet | Contents |
|-------|----------|
| 📊 Executive Summary | KPI cards, module summary table, run metadata |
| 📋 Full Test Results | All 104 test cases with status, duration, errors, screenshot links |
| 📁 Module Analysis | Per-module pass/fail breakdown with averages |
| ❌ Failures Log | Filtered view of only failed test cases |
| 📸 Screenshots Index | Links to all captured failure screenshots |

---

## 🧪 Test Modules Covered

| Module | Count | Test IDs |
|--------|-------|----------|
| Authentication | 15 | CC-AUTH-001 to CC-AUTH-015 |
| Profile Management | 8 | CC-PROF-001 to CC-PROF-008 |
| Event Feed | 13 | CC-FEED-001 to CC-FEED-013 |
| Event Registration | 8 | CC-REG-001 to CC-REG-008 |
| Notifications | 5 | CC-NOTIF-001 to CC-NOTIF-005 |
| Organizer Panel | 6 | CC-ORG-001 to CC-ORG-006 |
| Admin Panel | 5 | CC-ADMIN-001 to CC-ADMIN-005 |
| UI & Navigation | 13 | CC-UI-001 to CC-UI-013 |
| Search & Filter | 7 | CC-SRCH-001 to CC-SRCH-007 |
| Performance | 5 | CC-PERF-001 to CC-PERF-005 |
| Security | 5 | CC-SEC-001 to CC-SEC-005 |
| Accessibility | 4 | CC-ACC-001 to CC-ACC-004 |
| Data Integrity | 5 | CC-DATA-001 to CC-DATA-005 |
| **Total** | **104** | |

---

## ⚙️ Configuration

Edit `config.py` to change:
- `APPIUM_SERVER_URL` — Appium server address
- `TEST_CREDENTIALS` — Test account credentials
- `ELEMENT_WAIT_TIMEOUT` — Element find timeout (default: 10s)
- `CAPABILITIES` — Android device capabilities

---

## 🔧 Troubleshooting

| Issue | Solution |
|-------|----------|
| `Appium connection failed` | Run `appium server --port 4723` first |
| `No devices detected` | Check `adb devices`, enable USB debugging |
| `App not found` | Build APK: `flutter build apk --debug` |
| `TimeoutException` | Increase `ELEMENT_WAIT_TIMEOUT` in config.py |
| `Permission denied` | Ensure `autoGrantPermissions: True` in capabilities |
| `Import error` | Run `pip install -r requirements.txt` |

---

## 📝 Test Credentials

Update credentials in `config.py` → `TEST_CREDENTIALS`:

```python
TEST_CREDENTIALS = {
    "student":   {"email": "test_student@campus.edu",  "password": "password123"},
    "organizer": {"email": "organizer@campus.edu",     "password": "password123"},
    "admin":     {"email": "admin@campus.edu",         "password": "password123"},
}
```

---

*Generated for Campus Connect Flutter Android Application*
