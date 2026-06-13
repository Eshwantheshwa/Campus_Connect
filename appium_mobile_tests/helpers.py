"""
╔══════════════════════════════════════════════════════════════════╗
║         CAMPUS CONNECT - APPIUM TEST UTILITY HELPERS             ║
║         Shared helper functions for all test modules             ║
╚══════════════════════════════════════════════════════════════════╝
"""

import os
import time
from datetime import datetime

try:
    from appium.webdriver.common.appiumby import AppiumBy
    from selenium.webdriver.support.ui import WebDriverWait
    from selenium.webdriver.support import expected_conditions as EC
    from selenium.common.exceptions import TimeoutException, NoSuchElementException, WebDriverException
    SELENIUM_AVAILABLE = True
except ImportError:
    SELENIUM_AVAILABLE = False

from config import SCREENSHOTS_DIR, ELEMENT_WAIT_TIMEOUT, NAVIGATION_WAIT_TIMEOUT, ANIMATION_WAIT


# ─── Screenshot Utilities ─────────────────────────────────────────────────────

def capture_screenshot(driver, test_id: str) -> str:
    """
    Captures a screenshot of the current device screen and saves it to
    the screenshots directory with a timestamped filename.

    Args:
        driver: Active Appium WebDriver instance.
        test_id: Test case ID (e.g., 'CC-AUTH-001') used for filename.

    Returns:
        Absolute path to saved screenshot file, or empty string on failure.
    """
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    safe_id = test_id.lower().replace("-", "_")
    filename = f"{safe_id}_{timestamp}.png"
    filepath = os.path.join(SCREENSHOTS_DIR, filename)
    try:
        driver.save_screenshot(filepath)
        return filepath
    except Exception as e:
        print(f"    [!] Screenshot failed for {test_id}: {e}")
        return ""


def create_placeholder_screenshot(test_id: str) -> str:
    """
    Creates a placeholder text file as a simulated screenshot (used in
    simulation mode when no real device is connected).

    Args:
        test_id: Test case ID for filename.

    Returns:
        Absolute path to placeholder file.
    """
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    safe_id = test_id.lower().replace("-", "_")
    filename = f"sim_{safe_id}_{timestamp}.txt"
    filepath = os.path.join(SCREENSHOTS_DIR, filename)
    try:
        with open(filepath, "w", encoding="utf-8") as f:
            f.write(f"[SIMULATION MODE] Screenshot placeholder\n")
            f.write(f"Test ID: {test_id}\n")
            f.write(f"Timestamp: {timestamp}\n")
            f.write(f"Note: Connect a real device and run without --simulate for actual screenshots.\n")
        return filepath
    except Exception as e:
        print(f"    [!] Placeholder creation failed: {e}")
        return ""


# ─── Element Finder Utilities ─────────────────────────────────────────────────

def safe_find(driver, by, value, timeout: int = ELEMENT_WAIT_TIMEOUT):
    """
    Safely finds an element without raising exceptions.

    Args:
        driver: Appium WebDriver instance.
        by: AppiumBy locator strategy.
        value: Locator value string.
        timeout: Maximum wait time in seconds.

    Returns:
        WebElement if found within timeout, None otherwise.
    """
    try:
        return WebDriverWait(driver, timeout).until(
            EC.presence_of_element_located((by, value))
        )
    except Exception:
        return None


def safe_click(driver, by, value, timeout: int = ELEMENT_WAIT_TIMEOUT) -> bool:
    """
    Safely clicks an element without raising exceptions.

    Args:
        driver: Appium WebDriver instance.
        by: AppiumBy locator strategy.
        value: Locator value string.
        timeout: Maximum wait time in seconds.

    Returns:
        True if element was found and clicked, False otherwise.
    """
    try:
        el = WebDriverWait(driver, timeout).until(
            EC.element_to_be_clickable((by, value))
        )
        el.click()
        return True
    except Exception:
        return False


def find_any(driver, xpaths: list, timeout: int = ELEMENT_WAIT_TIMEOUT):
    """
    Tries multiple XPath expressions and returns the first matching element.

    Args:
        driver: Appium WebDriver instance.
        xpaths: List of XPath strings to try in order.
        timeout: Timeout for each attempt (reduced to avoid long waits).

    Returns:
        First matching WebElement, or None if none found.
    """
    short_timeout = min(timeout, 4)
    for xpath in xpaths:
        el = safe_find(driver, AppiumBy.XPATH, xpath, timeout=short_timeout)
        if el is not None:
            return el
    return None


def find_by_text(driver, text: str, partial: bool = True, timeout: int = ELEMENT_WAIT_TIMEOUT):
    """
    Finds an element by its visible text.

    Args:
        driver: Appium WebDriver instance.
        text: Text to search for.
        partial: If True, uses contains() for partial matching.
        timeout: Wait timeout.

    Returns:
        WebElement or None.
    """
    if partial:
        xpath = f"//*[contains(@text,'{text}') or contains(@content-desc,'{text}')]"
    else:
        xpath = f"//*[@text='{text}' or @content-desc='{text}']"
    return safe_find(driver, AppiumBy.XPATH, xpath, timeout=timeout)


# ─── Gesture Utilities ────────────────────────────────────────────────────────

def swipe_up(driver, duration_ms: int = 700):
    """Performs a swipe-up gesture (scroll down) on the screen."""
    size = driver.get_window_size()
    w, h = size["width"], size["height"]
    driver.swipe(w // 2, int(h * 0.78), w // 2, int(h * 0.22), duration_ms)


def swipe_down(driver, duration_ms: int = 700):
    """Performs a swipe-down gesture (pull-to-refresh / scroll up) on the screen."""
    size = driver.get_window_size()
    w, h = size["width"], size["height"]
    driver.swipe(w // 2, int(h * 0.22), w // 2, int(h * 0.78), duration_ms)


def swipe_left(driver, duration_ms: int = 500):
    """Performs a swipe-left gesture."""
    size = driver.get_window_size()
    w, h = size["width"], size["height"]
    driver.swipe(int(w * 0.85), h // 2, int(w * 0.15), h // 2, duration_ms)


def press_back(driver):
    """Presses the Android hardware back button (keycode 4)."""
    driver.press_keycode(4)
    time.sleep(0.8)


def press_home(driver):
    """Presses the Android Home button (keycode 3)."""
    driver.press_keycode(3)
    time.sleep(1.0)


# ─── Navigation Helpers ───────────────────────────────────────────────────────

def navigate_to_login(driver) -> bool:
    """
    Ensures the app is on the Login screen.
    Handles onboarding screens if they appear.

    Returns:
        True if Login screen detected (EditText present), False otherwise.
    """
    # Try to skip onboarding if visible
    onboarding_actions = [
        "//*[contains(@content-desc,'Skip') or contains(@text,'Skip')]",
        "//*[contains(@content-desc,'Get Started') or contains(@text,'Get Started')]",
        "//*[contains(@content-desc,'Next') or contains(@text,'Next')]",
    ]
    for xpath in onboarding_actions:
        el = safe_find(driver, AppiumBy.XPATH, xpath, timeout=3)
        if el:
            try:
                el.click()
                time.sleep(ANIMATION_WAIT)
            except Exception:
                pass

    # Verify Login screen is visible
    login_field = safe_find(driver, AppiumBy.CLASS_NAME, "android.widget.EditText", timeout=6)
    return login_field is not None


def do_login(driver, email: str, password: str, wait_timeout: int = NAVIGATION_WAIT_TIMEOUT) -> bool:
    """
    Performs a complete login action with provided credentials.

    Args:
        driver: Appium WebDriver instance.
        email: Email address to enter.
        password: Password to enter.
        wait_timeout: Timeout for Sign In button.

    Returns:
        True if login action was initiated (Sign In clicked), False otherwise.
    """
    try:
        # Find all text input fields
        edit_texts = driver.find_elements(AppiumBy.CLASS_NAME, "android.widget.EditText")
        if len(edit_texts) < 2:
            return False

        # Fill email (first field)
        edit_texts[0].clear()
        time.sleep(0.3)
        edit_texts[0].send_keys(email)

        # Fill password (second field)
        edit_texts[1].clear()
        time.sleep(0.3)
        edit_texts[1].send_keys(password)
        time.sleep(0.5)

        # Find and click Sign In button
        sign_in = find_any(driver, [
            "//android.widget.Button[@content-desc='Sign In']",
            "//android.widget.Button[@text='Sign In']",
            "//*[@content-desc='Sign In']",
            "//*[@text='Sign In']",
            "//*[contains(@content-desc,'Sign In')]",
            "//*[contains(@text,'Sign In')]",
            "//*[contains(@content-desc,'Login')]",
        ], timeout=6)

        if sign_in:
            sign_in.click()
            return True
        return False
    except Exception as e:
        print(f"    [!] Login failed with exception: {e}")
        return False


def wait_for_home_screen(driver, timeout: int = 20) -> bool:
    """
    Waits for the Home dashboard to appear after login.

    Returns:
        True if home screen elements detected, False otherwise.
    """
    home_indicators = [
        "//*[contains(@content-desc,'Home')]",
        "//*[contains(@content-desc,'My Events')]",
        "//*[contains(@content-desc,'Profile')]",
        "//android.widget.BottomNavigationView",
    ]
    for xpath in home_indicators:
        el = safe_find(driver, AppiumBy.XPATH, xpath, timeout=timeout // len(home_indicators))
        if el:
            return True
    return False


def go_to_tab(driver, tab_name: str) -> bool:
    """
    Navigates to a bottom navigation tab by name.

    Args:
        driver: Appium WebDriver instance.
        tab_name: Name of the tab ('Home', 'My Events', 'Profile', etc.)

    Returns:
        True if tap was successful, False otherwise.
    """
    result = safe_click(
        driver,
        AppiumBy.XPATH,
        f"//*[contains(@content-desc,'{tab_name}') or contains(@text,'{tab_name}')]",
        timeout=5
    )
    time.sleep(ANIMATION_WAIT)
    return result


def go_to_home(driver):
    """Navigate to the Home tab."""
    go_to_tab(driver, "Home")


def go_to_my_events(driver):
    """Navigate to the My Events tab."""
    go_to_tab(driver, "My Events")


def go_to_profile(driver):
    """Navigate to the Profile tab."""
    go_to_tab(driver, "Profile")


def sign_out(driver) -> bool:
    """
    Attempts to sign out the current user.

    Returns:
        True if sign-out button was found and clicked, False otherwise.
    """
    go_to_profile(driver)
    time.sleep(ANIMATION_WAIT)

    sign_out_btn = find_any(driver, [
        "//*[contains(@content-desc,'Sign Out') or contains(@text,'Sign Out')]",
        "//*[contains(@content-desc,'Log Out') or contains(@text,'Log Out')]",
        "//*[contains(@content-desc,'Logout') or contains(@text,'Logout')]",
        "//*[contains(@content-desc,'SIGN OUT') or contains(@text,'SIGN OUT')]",
    ], timeout=6)

    if sign_out_btn:
        sign_out_btn.click()
        time.sleep(3)
        return True
    return False


def login_as(driver, role: str, credentials: dict) -> bool:
    """
    Logs in as a specific user role.

    Args:
        driver: Appium WebDriver instance.
        role: Role key ('student', 'organizer', 'admin')
        credentials: Dict with 'email' and 'password' keys.

    Returns:
        True if login was initiated and home screen reached.
    """
    navigate_to_login(driver)
    creds = credentials.get(role, {})
    if not creds:
        return False

    ok = do_login(driver, creds["email"], creds["password"])
    if ok:
        time.sleep(5)
        return wait_for_home_screen(driver, timeout=15)
    return False


def get_first_event_card(driver) -> object:
    """
    Finds and returns the first meaningful event card text view in the home feed.

    Returns:
        WebElement of first event card, or None.
    """
    go_to_home(driver)
    time.sleep(2)
    text_views = driver.find_elements(AppiumBy.CLASS_NAME, "android.widget.TextView")
    nav_names = {"Home", "My Events", "Profile", "Search", "Events", "Explore"}

    for tv in text_views[3:]:  # Skip first few (header/nav items)
        try:
            text = tv.get_attribute("text") or tv.get_attribute("content-desc") or ""
            if len(text) > 5 and text.strip() not in nav_names:
                return tv
        except Exception:
            continue
    return None
