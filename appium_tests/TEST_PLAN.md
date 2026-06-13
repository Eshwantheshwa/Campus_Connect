# Campus Connect Test Plan

## Overview

This document defines a complete test plan for the Campus Connect Android application. It includes:

- 110 unique test cases for functional / end-to-end coverage
- UI / UX test items
- Functional testing coverage
- Validation test coverage
- Unit testing coverage profile
- Deployable readiness status checklist

The plan is designed to work with the existing `appium_tests/` automation framework and to guide additional Flutter unit and integration testing.

---

## Summary by Category

1. Authentication & Access: 20 cases
2. Registration & Password Recovery: 16 cases
3. Home / Event Discovery: 18 cases
4. Event Detail & Participation: 16 cases
5. User Profile & Settings: 14 cases
6. Organizer Admin Flows: 10 cases
7. Admin / Management Flows: 10 cases
8. Notifications / Community / Support: 6 cases
9. UI / UX Review Items: 10 checks
10. Deployment / Validation / Release Status: 10 checks

Total unique test cases: 110

---

## Test Case Inventory

### Authentication & Access (20 cases)

1. Launch app and verify splash screen appears.
2. Verify app transitions from splash screen to login screen when user is not authenticated.
3. Verify login screen loads all expected fields and buttons.
4. Verify email field accepts valid email input.
5. Verify password field hides input and toggle visibility works.
6. Verify "Remember Me" option can be selected.
7. Verify login with valid student credentials succeeds.
8. Verify login with valid organizer credentials succeeds.
9. Verify login with valid admin credentials succeeds.
10. Verify login with invalid email format shows correct error.
11. Verify login with empty email shows required-field validation.
12. Verify login with empty password shows required-field validation.
13. Verify login with wrong password shows authentication error.
14. Verify login with unregistered email shows account-not-found error.
15. Verify successful login navigates to correct role-specific home screen.
16. Verify session persistence for "Remember Me" after app restart.
17. Verify logout returns user to splash/login flow.
18. Verify app does not allow access to protected screens after logout.
19. Verify login button is disabled or prevented when loading state is active.
20. Verify user is redirected properly from splash screen if already authenticated.

### Registration & Password Recovery (16 cases)

21. Verify registration screen loads all required fields.
22. Verify registration form validates empty name field.
23. Verify registration form validates empty email field.
24. Verify registration form validates empty password field.
25. Verify registration form validates empty student ID field.
26. Verify registration form accepts valid email format.
27. Verify weak password validation returns correct error.
28. Verify password strength / masked password behavior works.
29. Verify department dropdown shows available departments.
30. Verify role dropdown allows student, organizer, admin selection.
31. Verify register with existing email shows correct error.
32. Verify register with valid data completes successfully.
33. Verify registration navigates to correct landing page by role.
34. Verify back button returns to previous screen without creating account.
35. Verify forgot-password link opens password reset screen.
36. Verify password reset with valid email submits successfully.

### Home / Event Discovery (18 cases)

37. Verify home screen loads successfully after login.
38. Verify event discovery screen populates event list from Firestore.
39. Verify search input filters event list.
40. Verify event filter chips update event results.
41. Verify filter "All" returns all events.
42. Verify filter "Today" returns only today events.
43. Verify filter "Free" returns free events only.
44. Verify filter by category tag works.
45. Verify event cards display title, date, venue, and status.
46. Verify tapping event card opens event detail screen.
47. Verify home screen handles empty event list gracefully.
48. Verify event list scrolls smoothly and performance is acceptable.
49. Verify data refresh occurs when returning to home screen.
50. Verify current event counts and status chips appear as expected.
51. Verify home screen bottom navigation works between tabs.
52. Verify "My Events" tab loads correctly.
53. Verify profile access from home screen works.
54. Verify search query retains when navigating back.
55. Verify home UI displays with no text clipping or overflow.

### Event Detail & Participation (16 cases)

56. Verify event detail screen renders event title and tag.
57. Verify event detail screen shows date, time, venue and progress bars.
58. Verify event detail screen displays organizer stats.
59. Verify back navigation returns to event list.
60. Verify event registration button is visible for open events.
61. Verify event registration flow completes and confirmation is shown.
62. Verify registration prevents duplicate registration.
63. Verify full-capacity event shows appropriate disabled or waitlist state.
64. Verify event feedback screen opens after event completion.
65. Verify event check-in screen loads and tap actions respond.
66. Verify live updates screen loads and shows updates feed.
67. Verify registration confirmation screen navigates properly.
68. Verify event card details match event detail information.
69. Verify event detail content scrolls correctly on small devices.
70. Verify UI handles missing event fields without crashing.
71. Verify deep link support or direct navigation to event detail (if supported).

### User Profile & Settings (14 cases)

72. Verify profile screen loads and displays user name and email.
73. Verify profile screen shows department and badge/chip information.
74. Verify edit profile navigation opens edit form.
75. Verify profile statistics cards display events, clubs, points.
76. Verify edit profile form pre-fills current user data.
77. Verify edit profile saves updates successfully.
78. Verify profile logout button works.
79. Verify settings screen loads and shows toggles.
80. Verify toggling push notifications updates UI state.
81. Verify toggling email alerts updates UI state.
82. Verify toggling location services updates UI state.
83. Verify toggling dark mode updates the screen.
84. Verify settings menu items are clickable and show respective destinations.
85. Verify profile load error recovery gracefully handles missing user data.

### Organizer Admin Flows (10 cases)

86. Verify organizer dashboard loads with event summary cards.
87. Verify organizer logout returns to splash/login.
88. Verify send announcement card navigates to announcement screen.
89. Verify organizer weekly registration chart displays data.
90. Verify organizer active event cards display status correctly.
91. Verify event creation screen opens from organizer dashboard.
92. Verify creating or editing an event shows validation messages.
93. Verify organizer can access attendee management.
94. Verify app prevents unauthorized organizer actions when not logged in as organizer.
95. Verify organizer UI layout is consistent and accessible.

### Admin / Management Flows (10 cases)

96. Verify admin dashboard loads with total user and event stats.
97. Verify pending approval count displays correctly.
98. Verify admin "Manage Users" navigation opens user management.
99. Verify admin "Event Approvals" navigation opens approval screen.
100.  Verify admin logout returns to splash/login.
101.  Verify admin can see pending events if present.
102.  Verify admin dashboard correctly handles zero users or events.
103.  Verify admin UI card and quick action buttons are responsive.
104.  Verify user management screen handles user deletion safely.
105.  Verify system reports screen loads and displays report entries.

### Notifications / Community / Support (6 cases)

106. Verify notifications screen loads notification list.
107. Verify notification preferences screen toggles settings.
108. Verify community screen shows community groups or posts.
109. Verify help & support screen opens and displays support contact info.
110. Verify app navigates to notification or community details without errors.

---

## UI / UX Test Checklist (10 items)

1. Validate color contrast for text and interactive elements on dark theme.
2. Verify consistent font sizes and spacing across all screens.
3. Verify buttons and tappable cards have minimum 48x48 dp hit area.
4. Validate input fields show clear focus state and labels.
5. Verify dropdowns and filter chips are accessible and readable.
6. Verify loading indicators appear during network operations.
7. Verify error messages are visible and informative.
8. Validate responsive behavior on portrait and landscape orientations.
9. Verify iconography and status badges convey correct meaning.
10. Validate visual consistency across student, organizer, and admin flows.

---

## Functional Testing Coverage

Functional tests should validate the app’s behavior against requirements:

- authentication and role-specific routing
- registration and password recovery
- event discovery, search, and filtering
- event detail view and participation workflows
- profile management and personalization
- organizer announcement and event management flows
- admin dashboard, user management, and approval workflows
- notification, community, and support channels
- settings toggles and preferences

Each of the 110 cases should be translated into an automated functional test where feasible.

---

## Validation Testing Coverage

Validation tests focus on data correctness and boundary conditions:

- input validation for email, password, student ID, and required fields
- error handling for invalid credentials and account state
- persistence validation for remember-me and saved credentials
- filtering validation for event search/filter combinations
- role-based access enforcement and redirect validation
- UI field state validation when network or auth data is missing
- installation validation for Android package and app permission access

---

## Unit Testing Coverage

Recommended unit test areas:

- `AuthService.register()` should return proper error codes and success/null values
- `AuthService.login()` should validate credentials and map Firebase errors
- `AuthService.sendPasswordResetEmail()` should handle false email states
- `AuthService.getUserData()` should safely return user profile data or null
- `CredentialStorage.saveCredentials()` and `loadCredentials()` should persist values correctly
- `CredentialStorage.clearCredentials()` should remove stored data
- input field validators and UI helper functions in screens
- role-routing logic in `LoginScreen` and `RegisterScreen`
- playback of toggle state changes in `SettingsScreen`
- filter and search logic in `EventsScreen`

A strong unit test suite should cover at least 25 targeted assertions across these modules, with mocks for Firebase and secure storage.

---

## Deployable Readiness Status

The app should be reviewed against the following deployable criteria:

1. Build succeeds for Android debug and release modes.
2. Firebase authentication and Firestore access work with current environment.
3. App installs and launches cleanly on physical device and emulator.
4. Role-based navigation flows work for student, organizer, and admin accounts.
5. Network error handling is graceful and does not crash the app.
6. UI is responsive and accessible on standard Android screen sizes.
7. Appium E2E tests run successfully on a real Android device or emulator.
8. Excel test reports and screenshots are generated in `appium_tests/reports/` and `appium_tests/screenshots/`.
9. Required dependencies are documented in `appium_tests/requirements.txt`.
10. Production packaging and Android manifest settings are verified before release.

---

## How to Use This Test Plan

1. Review the numbered test cases and assign them to automation or manual test sessions.
2. Implement Appium test scripts for each critical path using `appium_tests/test_e2e.py` as the baseline.
3. Add Flutter unit tests under `test/` for `AuthService`, `CredentialStorage`, and screen input logic.
4. Use the summary and deployable checklist to certify release readiness.
5. Store test artifacts in dedicated folders:
   - `appium_tests/reports/`
   - `appium_tests/screenshots/`

---

## Notes

- The test cases are designed to be unique and cover every major app flow visible in the current codebase.
- This plan is intentionally broader than 100 cases to ensure full app coverage and reusable automation.
- For any missing screen detail, use the app’s current UI and Firebase data model to refine the test step.
