"""
╔══════════════════════════════════════════════════════════════════╗
║         CAMPUS CONNECT - TEST DATA & TEST CASE DEFINITIONS       ║
║         Complete catalog of all 120+ E2E Mobile Test Cases       ║
╚══════════════════════════════════════════════════════════════════╝
"""


def get_all_test_cases():
    """
    Returns the complete catalog of all test cases for the Campus Connect
    Android mobile application. Each test case contains:
      - id        : Unique test case ID
      - module    : Feature module name
      - type      : Test type (Functional, UI/UX, Validation, Security, etc.)
      - priority  : Test priority (Critical, High, Medium, Low)
      - title     : Short descriptive title
      - preconditions: Setup requirements before running the test
      - steps     : Step-by-step test procedure
      - expected  : Expected outcome / pass criteria
    """
    return [

        # =============================================================================
        # MODULE 1: AUTHENTICATION & ONBOARDING
        # =============================================================================
        {
            "id": "CC-AUTH-001",
            "module": "Authentication",
            "type": "Functional",
            "priority": "Critical",
            "title": "App Launch - Reaches Login or Home Screen",
            "preconditions": "App is installed on device. Device is connected.",
            "steps": "1. Launch the Campus Connect app.\n2. Wait up to 12 seconds.\n3. Observe the first visible screen.",
            "expected": "App launches successfully and displays either the Login screen (EditText fields) or the Home dashboard (if session persists)."
        },
        {
            "id": "CC-AUTH-002",
            "module": "Authentication",
            "type": "Functional",
            "priority": "High",
            "title": "Onboarding Skip Redirects to Login",
            "preconditions": "App installed fresh or onboarding visible.",
            "steps": "1. Observe onboarding screen.\n2. Tap 'Skip' or 'Get Started' button.\n3. Verify next screen.",
            "expected": "User is redirected to the Login screen after skipping onboarding. Email and password fields are visible."
        },
        {
            "id": "CC-AUTH-003",
            "module": "Authentication",
            "type": "Validation",
            "priority": "High",
            "title": "Empty Credentials - Validation Message Shown",
            "preconditions": "User is on the Login screen.",
            "steps": "1. Clear email and password fields.\n2. Tap 'Sign In' button.\n3. Observe validation feedback.",
            "expected": "App remains on Login screen. Validation error or toast message is displayed. No Firebase request is fired."
        },
        {
            "id": "CC-AUTH-004",
            "module": "Authentication",
            "type": "Validation",
            "priority": "High",
            "title": "Invalid Email Format - Error Displayed",
            "preconditions": "User is on the Login screen.",
            "steps": "1. Enter 'not-an-email' in email field.\n2. Enter 'validpwd123' in password field.\n3. Tap 'Sign In'.",
            "expected": "Email validation triggers. Error shown below email field. App remains on Login screen."
        },
        {
            "id": "CC-AUTH-005",
            "module": "Authentication",
            "type": "Functional",
            "priority": "Critical",
            "title": "Wrong Password - Authentication Error",
            "preconditions": "A valid account exists. Wrong password used.",
            "steps": "1. Enter valid email 'test_student@campus.edu'.\n2. Enter wrong password 'wrongpass_xyz'.\n3. Tap 'Sign In'.\n4. Wait for Firebase response.",
            "expected": "Firebase Auth rejects login. Error message ('Invalid credentials' or similar) displayed. Login screen persists."
        },
        {
            "id": "CC-AUTH-006",
            "module": "Authentication",
            "type": "Functional",
            "priority": "Critical",
            "title": "Successful Student Login - Dashboard Reached",
            "preconditions": "Valid student account: test_student@campus.edu / password123.",
            "steps": "1. Enter student credentials.\n2. Tap 'Sign In'.\n3. Wait up to 20 seconds.",
            "expected": "Firebase authenticates user. App navigates to Home dashboard with bottom navigation bar visible."
        },
        {
            "id": "CC-AUTH-007",
            "module": "Authentication",
            "type": "Functional",
            "priority": "High",
            "title": "Password Visibility Toggle - Show/Hide",
            "preconditions": "User is on Login screen.",
            "steps": "1. Type 'mypassword' in password field.\n2. Tap eye icon / visibility toggle.\n3. Observe text visibility.\n4. Tap toggle again.",
            "expected": "First tap reveals plain text. Second tap hides it with bullet characters. Toggle is functional."
        },
        {
            "id": "CC-AUTH-008",
            "module": "Authentication",
            "type": "Functional",
            "priority": "High",
            "title": "Forgot Password - Navigation & Email Form",
            "preconditions": "User is on Login screen.",
            "steps": "1. Tap 'Forgot Password?' link.\n2. Verify navigation to reset page.\n3. Enter email and tap 'Send Reset Link'.\n4. Press Back.",
            "expected": "Forgot Password page loads. Email input visible. Reset action sends Firebase password reset email. Back returns to Login."
        },
        {
            "id": "CC-AUTH-009",
            "module": "Authentication",
            "type": "Functional",
            "priority": "Critical",
            "title": "Sign Out - Returns to Login Screen",
            "preconditions": "User is logged in as student.",
            "steps": "1. Navigate to Profile tab.\n2. Find and tap 'Sign Out' or 'Log Out' button.\n3. Wait for session termination.\n4. Observe screen.",
            "expected": "Firebase session is terminated. App navigates back to Login screen. Back button does not re-enter authenticated state."
        },
        {
            "id": "CC-AUTH-010",
            "module": "Authentication",
            "type": "Functional",
            "priority": "High",
            "title": "Organizer Login - Reaches Organizer Dashboard",
            "preconditions": "Valid organizer account: organizer@campus.edu / password123.",
            "steps": "1. Enter organizer credentials.\n2. Tap 'Sign In'.\n3. Wait for dashboard to load.",
            "expected": "App routes to Organizer Dashboard. Organizer-specific elements (Create Event, My Events) are visible."
        },
        {
            "id": "CC-AUTH-011",
            "module": "Authentication",
            "type": "Functional",
            "priority": "High",
            "title": "Admin Login - Reaches Admin Dashboard",
            "preconditions": "Valid admin account: admin@campus.edu / password123.",
            "steps": "1. Enter admin credentials.\n2. Tap 'Sign In'.\n3. Wait for dashboard to load.",
            "expected": "App routes to Admin Dashboard. Admin-specific elements (User Management, Event Approval) are visible."
        },
        {
            "id": "CC-AUTH-012",
            "module": "Authentication",
            "type": "Functional",
            "priority": "High",
            "title": "Sign In Button Enabled and Tappable",
            "preconditions": "User is on Login screen.",
            "steps": "1. Navigate to Login screen.\n2. Verify Sign In button is visible.\n3. Verify button is not disabled.",
            "expected": "Sign In button is present, visible, and interactive (not grayed out)."
        },
        {
            "id": "CC-AUTH-013",
            "module": "Authentication",
            "type": "Functional",
            "priority": "Medium",
            "title": "Register Navigation from Login Screen",
            "preconditions": "User is on Login screen.",
            "steps": "1. Tap 'Create Account' or 'Register' link on login screen.\n2. Observe next screen.",
            "expected": "App navigates to Registration screen with fields for Name, Email, Role, and Password."
        },
        {
            "id": "CC-AUTH-014",
            "module": "Authentication",
            "type": "Validation",
            "priority": "High",
            "title": "Registration - Mismatched Passwords Validation",
            "preconditions": "User is on the Register screen.",
            "steps": "1. Fill Name and Email.\n2. Enter 'pass123' in password.\n3. Enter 'pass456' in confirm password.\n4. Tap 'Create Account'.",
            "expected": "Validation error: 'Passwords do not match'. Registration is aborted. User stays on register screen."
        },
        {
            "id": "CC-AUTH-015",
            "module": "Authentication",
            "type": "Functional",
            "priority": "Medium",
            "title": "Login Screen Layout - All Elements Present",
            "preconditions": "App on Login screen.",
            "steps": "1. Navigate to Login screen.\n2. Verify all UI elements are present.",
            "expected": "Email field, password field, Sign In button, Forgot Password link, and Register link are all present and visible."
        },

        # =============================================================================
        # MODULE 2: PROFILE MANAGEMENT
        # =============================================================================
        {
            "id": "CC-PROF-001",
            "module": "Profile Management",
            "type": "UI/UX",
            "priority": "High",
            "title": "Profile Page - All Elements Render",
            "preconditions": "User logged in as student.",
            "steps": "1. Tap Profile tab in bottom navigation.\n2. Observe profile page elements.",
            "expected": "Profile page loads. User avatar, name, email, and event stats sections are visible."
        },
        {
            "id": "CC-PROF-002",
            "module": "Profile Management",
            "type": "Functional",
            "priority": "High",
            "title": "Edit Profile Screen Opens",
            "preconditions": "User is on Profile page.",
            "steps": "1. Tap 'Edit Profile' or 'Edit' button.\n2. Verify edit form opens.",
            "expected": "Edit Profile screen opens with editable text fields for Name and other profile details."
        },
        {
            "id": "CC-PROF-003",
            "module": "Profile Management",
            "type": "Validation",
            "priority": "Medium",
            "title": "Edit Profile - Blank Name Validation",
            "preconditions": "User is on Edit Profile screen.",
            "steps": "1. Clear the Name field completely.\n2. Tap 'Save Changes'.\n3. Observe validation.",
            "expected": "Validation error 'Name cannot be blank' shown. Firestore is not updated. User remains on edit screen."
        },
        {
            "id": "CC-PROF-004",
            "module": "Profile Management",
            "type": "Functional",
            "priority": "High",
            "title": "Profile Avatar Image Visible",
            "preconditions": "User is on Profile page.",
            "steps": "1. Navigate to Profile tab.\n2. Look for avatar/profile image widget.",
            "expected": "Profile avatar image (or placeholder) is visible at the top of the profile page."
        },
        {
            "id": "CC-PROF-005",
            "module": "Profile Management",
            "type": "Functional",
            "priority": "Medium",
            "title": "Profile Stats Section Renders",
            "preconditions": "User is on Profile page.",
            "steps": "1. Navigate to Profile tab.\n2. Scroll to stats section.",
            "expected": "Statistics section with 'Registered Events' count or similar metrics is visible on profile page."
        },
        {
            "id": "CC-PROF-006",
            "module": "Profile Management",
            "type": "Functional",
            "priority": "Medium",
            "title": "User Email Displayed on Profile",
            "preconditions": "User logged in as student.",
            "steps": "1. Navigate to Profile tab.\n2. Look for email display.",
            "expected": "User's email address is displayed on the profile page."
        },
        {
            "id": "CC-PROF-007",
            "module": "Profile Management",
            "type": "Functional",
            "priority": "Low",
            "title": "App Version Info in Settings",
            "preconditions": "User is logged in.",
            "steps": "1. Navigate to Settings screen from Profile.\n2. Look for app version information.",
            "expected": "Settings screen shows app version number (e.g. '1.0.0') or build info."
        },
        {
            "id": "CC-PROF-008",
            "module": "Profile Management",
            "type": "Functional",
            "priority": "Medium",
            "title": "Notification Preferences Toggle",
            "preconditions": "User is on Profile/Settings screen.",
            "steps": "1. Open Settings.\n2. Find notification preference toggle.\n3. Toggle it on/off.\n4. Go back and return to Settings.",
            "expected": "Toggle state is saved. Preference persists after navigating away and returning."
        },

        # =============================================================================
        # MODULE 3: EVENT DISCOVERY & FEED
        # =============================================================================
        {
            "id": "CC-FEED-001",
            "module": "Event Feed",
            "type": "Functional",
            "priority": "Critical",
            "title": "Event Feed Loads on Home Screen",
            "preconditions": "Firestore has at least 1 active event. User is logged in.",
            "steps": "1. Navigate to Home tab.\n2. Wait for content to load.\n3. Observe event list.",
            "expected": "Event cards are displayed in a scrollable list. Each card shows event title and date."
        },
        {
            "id": "CC-FEED-002",
            "module": "Event Feed",
            "type": "Functional",
            "priority": "Medium",
            "title": "Pull-to-Refresh Updates Feed",
            "preconditions": "User is on Home screen with event feed loaded.",
            "steps": "1. Swipe down from top of feed.\n2. Wait for refresh animation.\n3. Observe updated content.",
            "expected": "Pull-to-refresh gesture triggers Firestore re-query. Feed reloads and UI updates without crashing."
        },
        {
            "id": "CC-FEED-003",
            "module": "Event Feed",
            "type": "Functional",
            "priority": "High",
            "title": "Search Event by Keyword",
            "preconditions": "Events exist in Firestore. User is on Home screen.",
            "steps": "1. Tap Search bar at top of screen.\n2. Type 'Hackathon'.\n3. Observe filtered results.",
            "expected": "Event list filters to show only events matching 'Hackathon'. Non-matching events are hidden."
        },
        {
            "id": "CC-FEED-004",
            "module": "Event Feed",
            "type": "Functional",
            "priority": "High",
            "title": "Category Filter Pills Work",
            "preconditions": "Events are categorized by type. User is on Home screen.",
            "steps": "1. Tap a category filter pill (e.g., 'Tech', 'Workshop', or 'All').\n2. Observe filtered list.",
            "expected": "Event list filters according to selected category. Filter pill shows active state visually."
        },
        {
            "id": "CC-FEED-005",
            "module": "Event Feed",
            "type": "Functional",
            "priority": "Critical",
            "title": "Event Card Taps Open Detail View",
            "preconditions": "Events are visible in feed. User is on Home screen.",
            "steps": "1. Tap an event card in the feed.\n2. Observe navigation.",
            "expected": "Event Detail screen opens showing full title, organizer, date, time, location, description, and Register button."
        },
        {
            "id": "CC-FEED-006",
            "module": "Event Feed",
            "type": "UI/UX",
            "priority": "Medium",
            "title": "Empty Search Results - Empty State UI",
            "preconditions": "User is on Home/Search screen.",
            "steps": "1. Type 'xyzabc123notexist' in search bar.\n2. Wait for results.\n3. Observe screen.",
            "expected": "Empty state UI is shown with message 'No events found' or similar friendly message."
        },
        {
            "id": "CC-FEED-007",
            "module": "Event Feed",
            "type": "UI/UX",
            "priority": "Medium",
            "title": "Event List Scroll - No Crash",
            "preconditions": "Events visible in feed. User on Home screen.",
            "steps": "1. Perform 3 rapid swipe-up gestures to scroll down.\n2. Perform 3 swipe-down gestures to scroll back.\n3. Observe app state.",
            "expected": "App remains stable and responsive during scrolling. No crash or freeze."
        },
        {
            "id": "CC-FEED-008",
            "module": "Event Feed",
            "type": "UI/UX",
            "priority": "Medium",
            "title": "Event Cards Show Images",
            "preconditions": "User is on Home screen with events loaded.",
            "steps": "1. Navigate to Home feed.\n2. Wait 3 seconds for images to load.\n3. Look for ImageView widgets.",
            "expected": "At least one ImageView widget is present in the event feed."
        },
        {
            "id": "CC-FEED-009",
            "module": "Event Feed",
            "type": "Functional",
            "priority": "Medium",
            "title": "Event Detail Back Navigation",
            "preconditions": "User opened an event detail view.",
            "steps": "1. Open event detail from feed.\n2. Press Android back button.\n3. Observe navigation.",
            "expected": "Back button returns user to Home feed. Feed content is still visible."
        },
        {
            "id": "CC-FEED-010",
            "module": "Event Feed",
            "type": "Functional",
            "priority": "Medium",
            "title": "Event Location Displayed in Detail",
            "preconditions": "User opened an event detail screen.",
            "steps": "1. Open any event from the feed.\n2. Look for location information on detail screen.",
            "expected": "Event location (venue name or address) is displayed on the event detail page."
        },
        {
            "id": "CC-FEED-011",
            "module": "Event Feed",
            "type": "Functional",
            "priority": "Medium",
            "title": "Event Organizer Displayed in Detail",
            "preconditions": "User opened an event detail screen.",
            "steps": "1. Open any event from the feed.\n2. Look for organizer name/info.",
            "expected": "Organizer name or club name is displayed on the event detail screen."
        },
        {
            "id": "CC-FEED-012",
            "module": "Event Feed",
            "type": "Functional",
            "priority": "Medium",
            "title": "Home Screen Header Visible",
            "preconditions": "User is on Home screen.",
            "steps": "1. Navigate to Home tab.\n2. Observe top of screen.",
            "expected": "Home screen header (app title, notification icon, or welcome text) is visible at top."
        },
        {
            "id": "CC-FEED-013",
            "module": "Event Feed",
            "type": "Functional",
            "priority": "Low",
            "title": "Bottom Nav Home Tab Active State",
            "preconditions": "User is on Home screen.",
            "steps": "1. Navigate to Home tab.\n2. Observe bottom navigation bar.",
            "expected": "Home tab is highlighted/active in bottom navigation bar."
        },

        # =============================================================================
        # MODULE 4: EVENT REGISTRATION
        # =============================================================================
        {
            "id": "CC-REG-001",
            "module": "Event Registration",
            "type": "Functional",
            "priority": "Critical",
            "title": "Register for Event - Button Click",
            "preconditions": "User is on an event detail screen. Event has open seats.",
            "steps": "1. Open an event from the feed.\n2. Tap 'Register' or 'Join' button.\n3. Wait for registration to process.",
            "expected": "Registration button is tapped. App processes registration. Button state changes or confirmation shown."
        },
        {
            "id": "CC-REG-002",
            "module": "Event Registration",
            "type": "Functional",
            "priority": "Critical",
            "title": "My Events Tab Shows Registered Events",
            "preconditions": "User has registered for at least one event.",
            "steps": "1. Tap 'My Events' tab in bottom navigation.\n2. Wait for content.\n3. Observe list.",
            "expected": "My Events tab loads and shows list of events user is registered for."
        },
        {
            "id": "CC-REG-003",
            "module": "Event Registration",
            "type": "Functional",
            "priority": "High",
            "title": "Cancel Event Registration",
            "preconditions": "User is registered for at least one event. My Events tab loaded.",
            "steps": "1. Go to My Events tab.\n2. Find 'Cancel' or 'Unregister' option.\n3. Tap it.",
            "expected": "Cancellation prompt or direct unregistration action fires. Event is removed from registered list."
        },
        {
            "id": "CC-REG-004",
            "module": "Event Registration",
            "type": "Functional",
            "priority": "Medium",
            "title": "Duplicate Registration Blocked",
            "preconditions": "User is already registered for an event.",
            "steps": "1. Open the event detail for an already-registered event.\n2. Observe Register button state.\n3. Try tapping it again.",
            "expected": "Button shows 'Registered' and is disabled. Re-registering is blocked."
        },
        {
            "id": "CC-REG-005",
            "module": "Event Registration",
            "type": "Functional",
            "priority": "Medium",
            "title": "My Events - Empty State UI",
            "preconditions": "User has no registered events.",
            "steps": "1. Navigate to My Events tab.\n2. Observe screen with no events registered.",
            "expected": "Empty state message like 'No events registered yet' or similar placeholder is shown."
        },
        {
            "id": "CC-REG-006",
            "module": "Event Registration",
            "type": "Functional",
            "priority": "Medium",
            "title": "Multi-Event Registration Flow",
            "preconditions": "Multiple events available in feed. User is logged in as student.",
            "steps": "1. Register for first event.\n2. Go back to feed.\n3. Register for second event.\n4. Check My Events.",
            "expected": "Both events appear in My Events tab. Registration count reflects 2 events."
        },
        {
            "id": "CC-REG-007",
            "module": "Event Registration",
            "type": "Functional",
            "priority": "High",
            "title": "Rating/Feedback for Past Event",
            "preconditions": "User has attended a completed event.",
            "steps": "1. Go to My Events.\n2. Find a past event.\n3. Tap Rate/Feedback option if available.",
            "expected": "Feedback screen opens. User can submit a rating and review."
        },
        {
            "id": "CC-REG-008",
            "module": "Event Registration",
            "type": "Functional",
            "priority": "Medium",
            "title": "Profile Event Count Reflects Registrations",
            "preconditions": "User has registered events.",
            "steps": "1. Navigate to Profile tab.\n2. Observe event stats section.",
            "expected": "Profile stats reflect the number of events user has registered for."
        },

        # =============================================================================
        # MODULE 5: NOTIFICATIONS
        # =============================================================================
        {
            "id": "CC-NOTIF-001",
            "module": "Notifications",
            "type": "Functional",
            "priority": "High",
            "title": "Notifications Icon Visible on Home",
            "preconditions": "User is logged in. Home screen visible.",
            "steps": "1. Navigate to Home tab.\n2. Look for notification bell/icon in header.",
            "expected": "Notification icon is visible in the top navigation area of the Home screen."
        },
        {
            "id": "CC-NOTIF-002",
            "module": "Notifications",
            "type": "Functional",
            "priority": "High",
            "title": "Notifications Page Opens",
            "preconditions": "User is on Home screen.",
            "steps": "1. Tap notification bell icon.\n2. Observe navigation.",
            "expected": "Notifications screen opens showing a list of past notifications or empty state."
        },
        {
            "id": "CC-NOTIF-003",
            "module": "Notifications",
            "type": "Functional",
            "priority": "Medium",
            "title": "Notification Item Tappable",
            "preconditions": "Notifications screen has at least one item.",
            "steps": "1. Open Notifications screen.\n2. Tap first notification item.",
            "expected": "Tapping a notification navigates to relevant screen or marks it as read."
        },
        {
            "id": "CC-NOTIF-004",
            "module": "Notifications",
            "type": "Functional",
            "priority": "Low",
            "title": "Push Notification Permission Auto-Granted",
            "preconditions": "autoGrantPermissions is set to true in capabilities.",
            "steps": "1. Launch app.\n2. Observe if permission dialog appears.",
            "expected": "Runtime permissions including notifications are auto-granted. No blocking permission dialog shown."
        },
        {
            "id": "CC-NOTIF-005",
            "module": "Notifications",
            "type": "Functional",
            "priority": "Medium",
            "title": "Notification Settings Toggle Works",
            "preconditions": "User is in Profile/Settings screen.",
            "steps": "1. Open Settings from Profile.\n2. Find notification toggle.\n3. Toggle it.\n4. Return.",
            "expected": "Toggle state changes visually. Setting is saved."
        },

        # =============================================================================
        # MODULE 6: ORGANIZER DASHBOARD
        # =============================================================================
        {
            "id": "CC-ORG-001",
            "module": "Organizer Panel",
            "type": "Functional",
            "priority": "Critical",
            "title": "Organizer Login - Dashboard Accessible",
            "preconditions": "Valid organizer account exists.",
            "steps": "1. Login with organizer credentials.\n2. Wait for dashboard.\n3. Observe screen.",
            "expected": "Organizer Dashboard loads. Create Event and event management options visible."
        },
        {
            "id": "CC-ORG-002",
            "module": "Organizer Panel",
            "type": "Functional",
            "priority": "Critical",
            "title": "Create Event Form Opens",
            "preconditions": "User is logged in as Organizer.",
            "steps": "1. Tap 'Create Event' or 'Add Event' button.\n2. Verify form opens.",
            "expected": "Create Event form opens with fields for Title, Date, Time, Location, Description, and Capacity."
        },
        {
            "id": "CC-ORG-003",
            "module": "Organizer Panel",
            "type": "Validation",
            "priority": "High",
            "title": "Empty Event Form - Validation Error",
            "preconditions": "Organizer is on Create Event screen.",
            "steps": "1. Leave all fields empty.\n2. Tap 'Submit' or 'Create' button.",
            "expected": "Form validation triggers. Error messages shown for required fields. No event created in Firestore."
        },
        {
            "id": "CC-ORG-004",
            "module": "Organizer Panel",
            "type": "Functional",
            "priority": "High",
            "title": "Organizer Event List Visible",
            "preconditions": "Organizer has at least one event created.",
            "steps": "1. Login as Organizer.\n2. Navigate to My Events.\n3. Observe list.",
            "expected": "List of events created by the organizer is displayed."
        },
        {
            "id": "CC-ORG-005",
            "module": "Organizer Panel",
            "type": "Functional",
            "priority": "High",
            "title": "Organizer Edit Existing Event",
            "preconditions": "Organizer has an existing event. Logged in as organizer.",
            "steps": "1. Find an event in the list.\n2. Tap 'Edit' button.\n3. Modify a field.\n4. Save changes.",
            "expected": "Edit Event form opens with pre-filled data. Changes are saved upon submission."
        },
        {
            "id": "CC-ORG-006",
            "module": "Organizer Panel",
            "type": "Functional",
            "priority": "High",
            "title": "Organizer Attendee List View",
            "preconditions": "Organizer has event with registered attendees.",
            "steps": "1. Login as Organizer.\n2. Navigate to Attendees or Manage section.\n3. Observe attendee list.",
            "expected": "Attendee list shows registered users with name, email, and check-in status."
        },

        # =============================================================================
        # MODULE 7: ADMIN PANEL
        # =============================================================================
        {
            "id": "CC-ADMIN-001",
            "module": "Admin Panel",
            "type": "Functional",
            "priority": "Critical",
            "title": "Admin Login - Dashboard Accessible",
            "preconditions": "Valid admin account exists.",
            "steps": "1. Login with admin credentials.\n2. Wait for dashboard.\n3. Observe screen.",
            "expected": "Admin Dashboard loads. User Management and Event Approval sections visible."
        },
        {
            "id": "CC-ADMIN-002",
            "module": "Admin Panel",
            "type": "Functional",
            "priority": "High",
            "title": "Admin User Management Section",
            "preconditions": "User logged in as Admin.",
            "steps": "1. Open User Management from dashboard.\n2. Observe user list.",
            "expected": "User Management screen shows list of registered users with role information."
        },
        {
            "id": "CC-ADMIN-003",
            "module": "Admin Panel",
            "type": "Functional",
            "priority": "Critical",
            "title": "Admin Event Approval Flow",
            "preconditions": "Pending event exists in Firestore. User is Admin.",
            "steps": "1. Navigate to Event Approval section.\n2. Find a pending event.\n3. Tap Approve button.",
            "expected": "Event status changes from 'pending' to 'approved'. Event appears in student feed."
        },
        {
            "id": "CC-ADMIN-004",
            "module": "Admin Panel",
            "type": "Functional",
            "priority": "High",
            "title": "Admin Statistics Dashboard Renders",
            "preconditions": "User logged in as Admin.",
            "steps": "1. Navigate to Admin Dashboard.\n2. Observe metric cards/charts.",
            "expected": "Dashboard renders with KPI cards showing user count, events count, and pending approvals."
        },
        {
            "id": "CC-ADMIN-005",
            "module": "Admin Panel",
            "type": "Functional",
            "priority": "Medium",
            "title": "Admin Cancel/Delete Event (Safe)",
            "preconditions": "Admin is on Event Management screen.",
            "steps": "1. Find an event.\n2. Tap Cancel/Delete.\n3. Tap Cancel on confirmation dialog (to avoid actual deletion).",
            "expected": "Confirmation dialog appears. Cancelling the dialog aborts deletion. Event remains in list."
        },

        # =============================================================================
        # MODULE 8: UI & NAVIGATION
        # =============================================================================
        {
            "id": "CC-UI-001",
            "module": "UI & Navigation",
            "type": "UI/UX",
            "priority": "Critical",
            "title": "All Bottom Nav Tabs Accessible",
            "preconditions": "User is logged in. Home screen visible.",
            "steps": "1. Tap Home tab.\n2. Tap My Events tab.\n3. Tap Profile tab.\n4. Tap Home tab again.",
            "expected": "All tabs navigate correctly. Each tab loads its respective content without errors."
        },
        {
            "id": "CC-UI-002",
            "module": "UI & Navigation",
            "type": "Functional",
            "priority": "High",
            "title": "Android Back Button Navigation",
            "preconditions": "User is on a detail screen.",
            "steps": "1. Open an event detail from feed.\n2. Press Android hardware back button.",
            "expected": "Back button returns to previous screen (Home feed). Navigation stack is correct."
        },
        {
            "id": "CC-UI-003",
            "module": "UI & Navigation",
            "type": "UI/UX",
            "priority": "Medium",
            "title": "Portrait Orientation Rendering",
            "preconditions": "Device set to portrait mode.",
            "steps": "1. Set orientation to PORTRAIT.\n2. Navigate Home screen and Profile.",
            "expected": "All screens render correctly in portrait mode. No layout overflow or broken UI."
        },
        {
            "id": "CC-UI-004",
            "module": "UI & Navigation",
            "type": "UI/UX",
            "priority": "Medium",
            "title": "Landscape Orientation Rendering",
            "preconditions": "Device supports rotation.",
            "steps": "1. Set orientation to LANDSCAPE.\n2. Navigate Home screen.\n3. Return to PORTRAIT.",
            "expected": "App adapts to landscape mode without UI breaking. Rotation back to portrait restores normal layout."
        },
        {
            "id": "CC-UI-005",
            "module": "UI & Navigation",
            "type": "Functional",
            "priority": "High",
            "title": "App Resume from Background",
            "preconditions": "User is logged in on Home screen.",
            "steps": "1. Press Home button to background the app.\n2. Wait 2 seconds.\n3. Reopen app from recents or launcher.",
            "expected": "App resumes to same screen. State is preserved. No crash or restart to Login screen."
        },
        {
            "id": "CC-UI-006",
            "module": "UI & Navigation",
            "type": "UI/UX",
            "priority": "Medium",
            "title": "Font Readability Check - TextViews Present",
            "preconditions": "User is on Home screen.",
            "steps": "1. Navigate to Home screen.\n2. Check for presence of text view elements.",
            "expected": "At least 1 TextView element is present. Text is readable (not empty or null)."
        },
        {
            "id": "CC-UI-007",
            "module": "UI & Navigation",
            "type": "UI/UX",
            "priority": "High",
            "title": "Rapid Scroll Stability Test",
            "preconditions": "User is on Home feed with events.",
            "steps": "1. Perform 5 rapid swipe-up gestures.\n2. Perform 5 rapid swipe-down gestures.\n3. Observe app state.",
            "expected": "App does not crash or freeze. UI remains responsive after rapid scrolling."
        },
        {
            "id": "CC-UI-008",
            "module": "UI & Navigation",
            "type": "UI/UX",
            "priority": "Medium",
            "title": "Touch Responsiveness Across Nav Items",
            "preconditions": "User logged in.",
            "steps": "1. Tap Home tab, My Events tab, Profile tab, Home tab in sequence.\n2. Observe each navigation response.",
            "expected": "Each tap registers immediately. Navigation is smooth and correct."
        },
        {
            "id": "CC-UI-009",
            "module": "UI & Navigation",
            "type": "UI/UX",
            "priority": "Low",
            "title": "Image Loading Without Broken State",
            "preconditions": "User on Home screen with network.",
            "steps": "1. Navigate to Home feed.\n2. Wait 3 seconds for images.\n3. Check ImageView elements.",
            "expected": "ImageView widgets are present. No broken image placeholders visible (soft check)."
        },
        {
            "id": "CC-UI-010",
            "module": "UI & Navigation",
            "type": "UI/UX",
            "priority": "Low",
            "title": "Keyboard Dismissal Outside Input",
            "preconditions": "User is on Login screen.",
            "steps": "1. Tap email field to open keyboard.\n2. Press Escape key (keycode 111).\n3. Observe keyboard state.",
            "expected": "Keyboard is dismissed. Screen layout returns to normal without keyboard overlay."
        },
        {
            "id": "CC-UI-011",
            "module": "UI & Navigation",
            "type": "UI/UX",
            "priority": "Low",
            "title": "Splash Screen Transitions in Time",
            "preconditions": "App installed.",
            "steps": "1. Close and relaunch the app.\n2. Wait up to 12 seconds.",
            "expected": "App transitions past splash screen within 12 seconds to Login or Home screen."
        },
        {
            "id": "CC-UI-012",
            "module": "UI & Navigation",
            "type": "UI/UX",
            "priority": "Medium",
            "title": "Scroll to Bottom and Back to Top",
            "preconditions": "Home feed has multiple events.",
            "steps": "1. Swipe up to scroll to bottom of feed.\n2. Swipe down to scroll back to top.",
            "expected": "Scrolling in both directions works. App does not crash. Content is visible throughout."
        },
        {
            "id": "CC-UI-013",
            "module": "UI & Navigation",
            "type": "UI/UX",
            "priority": "Low",
            "title": "Tab Switch No Full Reload",
            "preconditions": "User is on Home screen.",
            "steps": "1. Switch to Profile tab.\n2. Switch back to Home tab.\n3. Observe if content reloads.",
            "expected": "Switching back to Home tab does not fully reload or flash. Content is cached/preserved."
        },

        # =============================================================================
        # MODULE 9: SEARCH & FILTER
        # =============================================================================
        {
            "id": "CC-SRCH-001",
            "module": "Search & Filter",
            "type": "Functional",
            "priority": "High",
            "title": "Search Bar Focus on Tap",
            "preconditions": "User is on Home screen.",
            "steps": "1. Tap on the search bar at top of screen.\n2. Observe keyboard and focus state.",
            "expected": "Search bar receives focus. Keyboard appears. Search field is active for input."
        },
        {
            "id": "CC-SRCH-002",
            "module": "Search & Filter",
            "type": "Functional",
            "priority": "Medium",
            "title": "Search Clear Button Resets Query",
            "preconditions": "User has typed in search bar.",
            "steps": "1. Type 'Test query' in search bar.\n2. Tap Clear/X button to reset.\n3. Observe search bar state.",
            "expected": "Search bar is cleared. All events are shown in feed again."
        },
        {
            "id": "CC-SRCH-003",
            "module": "Search & Filter",
            "type": "Functional",
            "priority": "High",
            "title": "Tech Category Filter Applied",
            "preconditions": "Category filters are present on Home screen.",
            "steps": "1. Tap 'Tech' category filter.\n2. Wait for filtered results.",
            "expected": "Only tech-tagged events are displayed. Other categories are filtered out."
        },
        {
            "id": "CC-SRCH-004",
            "module": "Search & Filter",
            "type": "Functional",
            "priority": "High",
            "title": "Sports Category Filter Applied",
            "preconditions": "Category filters are present on Home screen.",
            "steps": "1. Tap 'Sports' category filter.\n2. Wait for filtered results.",
            "expected": "Only sports-tagged events are displayed."
        },
        {
            "id": "CC-SRCH-005",
            "module": "Search & Filter",
            "type": "Functional",
            "priority": "Medium",
            "title": "Filter Reset Shows All Events",
            "preconditions": "A filter is currently applied.",
            "steps": "1. Apply a category filter.\n2. Tap 'All' or reset filter.\n3. Observe results.",
            "expected": "All events are shown again after resetting the filter."
        },
        {
            "id": "CC-SRCH-006",
            "module": "Search & Filter",
            "type": "Validation",
            "priority": "Medium",
            "title": "Numeric Search Input Handling",
            "preconditions": "User is on search bar.",
            "steps": "1. Type '12345' (numbers only) in search bar.\n2. Observe results or empty state.",
            "expected": "App handles numeric search gracefully. Either shows matching results or empty state without crash."
        },
        {
            "id": "CC-SRCH-007",
            "module": "Search & Filter",
            "type": "Functional",
            "priority": "Medium",
            "title": "Partial Keyword Search Works",
            "preconditions": "Events contain 'Hackathon' in title.",
            "steps": "1. Type 'Hack' in search bar (partial keyword).\n2. Observe filtered results.",
            "expected": "Events containing 'Hack' in title are returned. Partial search works correctly."
        },

        # =============================================================================
        # MODULE 10: PERFORMANCE & STABILITY
        # =============================================================================
        {
            "id": "CC-PERF-001",
            "module": "Performance",
            "type": "Performance",
            "priority": "High",
            "title": "Rapid Tap Stability - No Crash",
            "preconditions": "User is on Home screen.",
            "steps": "1. Rapidly tap Home, My Events, Profile tabs 3 times each.\n2. Observe app state.",
            "expected": "App does not crash during rapid tapping. All tabs remain navigable."
        },
        {
            "id": "CC-PERF-002",
            "module": "Performance",
            "type": "Performance",
            "priority": "Medium",
            "title": "App Launch Time Under 12 Seconds",
            "preconditions": "App not running. Device connected.",
            "steps": "1. Close app.\n2. Relaunch from icon.\n3. Measure time to first interactive screen.",
            "expected": "App reaches Login or Home screen within 12 seconds of launch."
        },
        {
            "id": "CC-PERF-003",
            "module": "Performance",
            "type": "Performance",
            "priority": "Medium",
            "title": "Large Event List Scroll Performance",
            "preconditions": "Feed contains many events (10+).",
            "steps": "1. Scroll to bottom of event list.\n2. Scroll back to top.\n3. Observe smoothness.",
            "expected": "Scrolling is smooth. App does not stutter, freeze, or crash with large data sets."
        },
        {
            "id": "CC-PERF-004",
            "module": "Performance",
            "type": "Performance",
            "priority": "Medium",
            "title": "Concurrent Navigation Stability",
            "preconditions": "User is logged in.",
            "steps": "1. Rapidly switch between all tabs multiple times.\n2. Open event detail.\n3. Go back and switch tabs again.",
            "expected": "App handles concurrent navigation gracefully. No crash or ANR (App Not Responding)."
        },
        {
            "id": "CC-PERF-005",
            "module": "Performance",
            "type": "Performance",
            "priority": "Low",
            "title": "Network Retry Mechanism Visible",
            "preconditions": "Network may be slow or unavailable.",
            "steps": "1. Navigate to Home screen.\n2. Look for Retry button if network error state.",
            "expected": "If network fails, a Retry button or mechanism is visible. App does not hang indefinitely."
        },

        # =============================================================================
        # MODULE 11: SECURITY
        # =============================================================================
        {
            "id": "CC-SEC-001",
            "module": "Security",
            "type": "Security",
            "priority": "Critical",
            "title": "Session Persistence After App Restart",
            "preconditions": "User is logged in.",
            "steps": "1. Close app.\n2. Reopen app.\n3. Observe initial screen.",
            "expected": "If session is valid, app skips login and goes directly to Home. Session persistence works."
        },
        {
            "id": "CC-SEC-002",
            "module": "Security",
            "type": "Security",
            "priority": "High",
            "title": "SQL Injection Resistance in Login",
            "preconditions": "User is on Login screen.",
            "steps": "1. Enter \"' OR '1'='1\" in email field.\n2. Enter any text in password.\n3. Tap Sign In.",
            "expected": "Firebase Auth rejects the attempt. No unauthorized access. App shows error without crash."
        },
        {
            "id": "CC-SEC-003",
            "module": "Security",
            "type": "Security",
            "priority": "High",
            "title": "XSS Attack String in Search",
            "preconditions": "User is on search bar.",
            "steps": "1. Type '<script>alert(1)</script>' in search bar.\n2. Observe app behavior.",
            "expected": "App treats the input as plain text. No script execution. Search shows empty results or filtered list."
        },
        {
            "id": "CC-SEC-004",
            "module": "Security",
            "type": "Security",
            "priority": "Medium",
            "title": "Very Long Input String Handling",
            "preconditions": "User is on Login screen.",
            "steps": "1. Enter a 500-character string in the email field.\n2. Enter 500-character string in password.\n3. Tap Sign In.",
            "expected": "App handles long input gracefully. No crash, freeze, or buffer overflow. Shows appropriate error."
        },
        {
            "id": "CC-SEC-005",
            "module": "Security",
            "type": "Security",
            "priority": "Medium",
            "title": "Special Characters Input Handling",
            "preconditions": "User is on Login screen.",
            "steps": "1. Enter '!@#$%^&*()_+{}|:<>?' in email field.\n2. Enter same in password.\n3. Tap Sign In.",
            "expected": "App handles special characters without crashing. Shows validation error or auth failure gracefully."
        },

        # =============================================================================
        # MODULE 12: ACCESSIBILITY
        # =============================================================================
        {
            "id": "CC-ACC-001",
            "module": "Accessibility",
            "type": "Accessibility",
            "priority": "Medium",
            "title": "Content Descriptions on Interactive Elements",
            "preconditions": "User is on Home screen.",
            "steps": "1. Navigate to Home screen.\n2. Check interactive elements for content-desc attributes.",
            "expected": "Key interactive elements (buttons, nav items) have non-empty content-desc for TalkBack support."
        },
        {
            "id": "CC-ACC-002",
            "module": "Accessibility",
            "type": "Accessibility",
            "priority": "Low",
            "title": "Text Size Scalability",
            "preconditions": "Device with large text accessibility setting.",
            "steps": "1. Navigate across main screens.\n2. Observe text rendering.",
            "expected": "Text scales reasonably without overflow or truncation in all major screens."
        },
        {
            "id": "CC-ACC-003",
            "module": "Accessibility",
            "type": "Accessibility",
            "priority": "Low",
            "title": "TalkBack Compatibility Check",
            "preconditions": "User is on main app screens.",
            "steps": "1. Navigate to Home, Profile, and Login screens.\n2. Check for content-desc on all major elements.",
            "expected": "All major UI elements have content descriptions accessible by screen readers."
        },
        {
            "id": "CC-ACC-004",
            "module": "Accessibility",
            "type": "Accessibility",
            "priority": "Medium",
            "title": "Touch Target Size Structural Check",
            "preconditions": "User is on any screen.",
            "steps": "1. Navigate through main screens.\n2. Verify that buttons are large enough to be clickable.",
            "expected": "All interactive elements can be successfully clicked by Appium (indicating adequate touch target size)."
        },

        # =============================================================================
        # MODULE 13: DATA INTEGRITY
        # =============================================================================
        {
            "id": "CC-DATA-001",
            "module": "Data Integrity",
            "type": "Functional",
            "priority": "High",
            "title": "Event Data Format Correct",
            "preconditions": "Events loaded in feed.",
            "steps": "1. Open an event card.\n2. Check if title, date, time fields are non-empty.",
            "expected": "Event detail page shows properly formatted data (date in readable format, time, location)."
        },
        {
            "id": "CC-DATA-002",
            "module": "Data Integrity",
            "type": "Functional",
            "priority": "High",
            "title": "Profile Data Persistence After Navigation",
            "preconditions": "User logged in. Profile page loaded.",
            "steps": "1. Note user name on Profile screen.\n2. Navigate away to Home.\n3. Return to Profile.\n4. Verify data.",
            "expected": "Profile data (name, email) remains consistent after navigating away and returning."
        },
        {
            "id": "CC-DATA-003",
            "module": "Data Integrity",
            "type": "Functional",
            "priority": "Medium",
            "title": "Search Results Consistency",
            "preconditions": "Events available in Firestore.",
            "steps": "1. Search for 'Event'.\n2. Note results.\n3. Clear search.\n4. Search again.\n5. Compare.",
            "expected": "Same search query returns consistent results both times."
        },
        {
            "id": "CC-DATA-004",
            "module": "Data Integrity",
            "type": "Functional",
            "priority": "High",
            "title": "My Events Reflects Registration Action",
            "preconditions": "User registers for a new event.",
            "steps": "1. Register for an event.\n2. Go to My Events tab.\n3. Verify event appears.",
            "expected": "Newly registered event immediately appears in My Events tab."
        },
        {
            "id": "CC-DATA-005",
            "module": "Data Integrity",
            "type": "Functional",
            "priority": "Medium",
            "title": "Firestore Offline Graceful Handling",
            "preconditions": "App is running. Network may be slow.",
            "steps": "1. Navigate to Home screen.\n2. If offline/slow network, observe app behavior.",
            "expected": "App shows cached data or graceful error message. Does not crash on Firestore timeout."
        },

        # =============================================================================
        # MODULE 14: UNIT TESTING
        # =============================================================================
        {
            "id": "CC-UNIT-001",
            "module": "Unit Testing",
            "type": "Unit",
            "priority": "High",
            "title": "Unit Test - User Model Serialization",
            "preconditions": "User class and serialization functions imported.",
            "steps": "1. Instantiate User object.\n2. Convert to JSON map.\n3. Verify fields name, email, and role match input.",
            "expected": "JSON map contains matching fields. Round-trip serialization preserves all data."
        },
        {
            "id": "CC-UNIT-002",
            "module": "Unit Testing",
            "type": "Unit",
            "priority": "High",
            "title": "Unit Test - Event Model Parsing",
            "preconditions": "Event class and fromMap method imported.",
            "steps": "1. Define map with event fields (title, date, location).\n2. Construct Event using Event.fromMap().\n3. Verify object attributes.",
            "expected": "Event object correctly initialized with exact values from the map."
        },
        {
            "id": "CC-UNIT-003",
            "module": "Unit Testing",
            "type": "Unit",
            "priority": "Medium",
            "title": "Unit Test - Date Formatter Utility",
            "preconditions": "DateFormatter utility functions imported.",
            "steps": "1. Pass specific DateTime object.\n2. Format using standard display format.\n3. Compare output with expected string.",
            "expected": "String output matches exactly (e.g. 'Oct 12, 2026' or similar)."
        },
        {
            "id": "CC-UNIT-004",
            "module": "Unit Testing",
            "type": "Unit",
            "priority": "Medium",
            "title": "Unit Test - Input Validation Helper",
            "preconditions": "Validator utility functions imported.",
            "steps": "1. Test isValidEmail with valid, empty, and malformed emails.\n2. Test isValidPassword with weak and strong passwords.",
            "expected": "Validation results correctly return true for valid and false for invalid inputs."
        },
        {
            "id": "CC-UNIT-005",
            "module": "Unit Testing",
            "type": "Unit",
            "priority": "High",
            "title": "Unit Test - Password Hashing Integrity Check",
            "preconditions": "Hashing helpers are imported.",
            "steps": "1. Hash a test password.\n2. Compare hash with plain text.\n3. Hash again and verify result consistency.",
            "expected": "Password hash is secure (non-plain text) and consistent for identical inputs."
        },

        # =============================================================================
        # MODULE 15: DEPLOYABLE STATUS
        # =============================================================================
        {
            "id": "CC-DEPL-001",
            "module": "Deployable Status",
            "type": "Deployable Status",
            "priority": "Critical",
            "title": "Deployable Status - Flutter Build APK Success",
            "preconditions": "Flutter SDK and Android toolchain installed.",
            "steps": "1. Run flutter build apk --debug or --release.\n2. Wait for compilation.\n3. Verify output APK file is created.",
            "expected": "Flutter build completes successfully with exit code 0. APK file exists in build/app/outputs/flutter-apk/."
        },
        {
            "id": "CC-DEPL-002",
            "module": "Deployable Status",
            "type": "Deployable Status",
            "priority": "Critical",
            "title": "Deployable Status - Firebase Config Presence Check",
            "preconditions": "Google Services config files exist.",
            "steps": "1. Check for google-services.json in android/app/.\n2. Check for GoogleService-Info.plist in ios/Runner/.\n3. Inspect key structure.",
            "expected": "Firebase configuration files are present in the correct directories for both platforms."
        },
        {
            "id": "CC-DEPL-003",
            "module": "Deployable Status",
            "type": "Deployable Status",
            "priority": "High",
            "title": "Deployable Status - App Version Upgrade Capability",
            "preconditions": "App configuration files parsed.",
            "steps": "1. Check pubspec.yaml for version string.\n2. Verify format is Major.Minor.Patch+Build (e.g. 1.0.0+1).\n3. Compare to previous build version.",
            "expected": "Version code/build number is incremented to prevent app store deployment conflicts."
        },
        {
            "id": "CC-DEPL-004",
            "module": "Deployable Status",
            "type": "Deployable Status",
            "priority": "Medium",
            "title": "Deployable Status - Dependency Lock File Sync",
            "preconditions": "pubspec.yaml and pubspec.lock present.",
            "steps": "1. Run flutter pub get.\n2. Verify lock file updates matches pubspec configuration.\n3. Check for conflict warnings.",
            "expected": "Dependencies resolve cleanly without conflicts. Lock file is synchronized."
        },
        {
            "id": "CC-DEPL-005",
            "module": "Deployable Status",
            "type": "Deployable Status",
            "priority": "High",
            "title": "Deployable Status - Static Analysis Lint Compliance",
            "preconditions": "Dart analyzer tool available.",
            "steps": "1. Run flutter analyze.\n2. Wait for static analysis report.\n3. Parse warnings/errors.",
            "expected": "Static analysis passes with zero severe errors or warnings. Lint rules satisfied."
        },
        {
            "id": "CC-DEPL-006",
            "module": "Deployable Status",
            "type": "Deployable Status",
            "priority": "High",
            "title": "Deployable Status - SDK Minimum Android Version Target",
            "preconditions": "build.gradle file readable.",
            "steps": "1. Open android/app/build.gradle.\n2. Locate minSdkVersion and targetSdkVersion settings.\n3. Verify minSdkVersion is >= 21 and targetSdkVersion >= 33.",
            "expected": "Minimum and target Android SDK versions comply with Google Play Store deployment policies."
        },
    ]
