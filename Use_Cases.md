# DHM System - Use Cases Documentation

## Table of Contents
1. [Overview](#overview)
2. [User Authentication](#user-authentication)
3. [Profile Management](#profile-management)
4. [Contact Configuration](#contact-configuration)
5. [Activity Tracking](#activity-tracking)
6. [Messaging Methods](#messaging-methods)
7. [Screen State Monitoring](#screen-state-monitoring)
8. [Theme Management](#theme-management)
9. [AI Assistant](#ai-assistant)
10. [Navigation](#navigation)

---

## Overview

The DHM System (DH Message System) is a comprehensive messaging platform designed to streamline communication and activity tracking. The application provides users with multiple messaging methods, automatic screen state monitoring, contact management, and activity logging capabilities.

**Key Features:**
- User authentication and profile management
- Emergency contact configuration (up to 3 contacts)
- Multiple messaging methods (SMS, Email, WhatsApp, Location sharing)
- Automatic SMS sending based on screen inactivity
- Activity history tracking
- Dark/Light theme support
- AI Assistant chat functionality

---

## User Authentication

### UC-001: User Registration (Signup)

**Actor:** Guest User  
**Precondition:** User is not logged in  
**Main Flow:**
1. User navigates to the Signup page
2. User fills in the registration form with:
   - Name (required, max 30 characters)
   - Email (required, valid email format, max 40 characters)
   - Password (required, max 30 characters)
   - Role (required, max 30 characters)
   - Short Description (optional, max 200 characters)
   - Phone Number (optional, without country code)
   - Address (optional, max 100 characters)
3. User clicks "Sign up" button
4. System validates the form data
5. System checks if a user account already exists
6. System creates a new user account with "Active" status
7. System logs the activity "Account Created"
8. System displays success message "Signup successful. You can now log in."

**Alternative Flow:**
- If a user account already exists, system displays "A user account already exists. Please log in instead."
- If validation fails, system displays appropriate error messages

**Postcondition:** User account is created and stored in the database

---

### UC-002: User Login

**Actor:** Registered User  
**Precondition:** User has a registered account  
**Main Flow:**
1. User navigates to the Login page
2. User enters email address
3. User enters password
4. User clicks "Login" button
5. System validates the credentials
6. System authenticates the user
7. System loads user details (name, email)
8. System saves login state using SharedPreferences
9. System logs the activity "Logged In"
10. System redirects user to the Home page
11. System displays success message "Login successful. Welcome!"

**Alternative Flow:**
- If credentials are invalid, system displays "Login Failed - Invalid email or password."
- If validation fails, system displays appropriate error messages

**Postcondition:** User is logged in and session is maintained

---

### UC-003: User Logout

**Actor:** Logged-in User  
**Precondition:** User is currently logged in  
**Main Flow:**
1. User clicks the logout icon in the drawer menu
2. System displays logout confirmation dialog
3. User confirms logout by clicking "Logout" button
4. System clears user session data from SharedPreferences
5. System clears user details (name, email)
6. System logs the activity "Logout"
7. System displays success message "Logged out successfully."
8. System redirects user to the Home page as a guest

**Alternative Flow:**
- User can cancel logout by clicking "Close" button

**Postcondition:** User is logged out and session is cleared

---

### UC-004: Forgot Credentials Recovery

**Actor:** Registered User  
**Precondition:** User has a registered account with a phone number  
**Main Flow:**
1. User navigates to the Login page
2. User clicks "Forgot Credentials?" link
3. System displays forgot credentials dialog
4. User enters registered contact number
5. User clicks "Send" button
6. System validates the phone number
7. System retrieves user credentials (email and password)
8. System sends SMS with credentials to the user's phone
9. System logs the activity "Credentials Sent"
10. System displays success message "Credentials sent to your phone number"

**Alternative Flow:**
- If phone number is not registered, system displays "Not registered contact number"
- If no SIM card is available, system displays "No SIM card available"

**Postcondition:** User receives credentials via SMS

---

## Profile Management

### UC-005: View Profile

**Actor:** Logged-in User  
**Precondition:** User is logged in  
**Main Flow:**
1. User navigates to Profile page via drawer menu
2. System loads user data from database
3. System displays profile information:
   - Profile avatar with name and role badge
   - About section (name, role, description)
   - Contact information (email, phone, address)
   - Account details (member since, account status)
   - Configured contacts list

**Postcondition:** User can view their profile information

---

### UC-006: Edit Profile

**Actor:** Logged-in User  
**Precondition:** User is logged in and on Profile page  
**Main Flow:**
1. User clicks the edit icon in the app bar
2. System enables edit mode for profile fields
3. User modifies the following fields:
   - Name
   - Role
   - About yourself (description)
   - Phone number
   - Address
4. User clicks the save icon
5. System displays save confirmation dialog
6. User confirms by clicking "Save Changes"
7. System updates user data in the database
8. System logs the activity "Profile Update"
9. System displays success message "User information updated successfully."
10. System reloads profile data

**Alternative Flow:**
- User can discard changes by clicking "Discard" in the confirmation dialog

**Postcondition:** User profile is updated in the database

---

### UC-007: Delete Account

**Actor:** Logged-in User  
**Precondition:** User is logged in and on Profile page  
**Main Flow:**
1. User clicks "Delete My Account" button
2. System displays delete confirmation dialog with warning:
   - All configurations will be removed
   - All saved contacts will be removed
   - Account will be permanently deleted
3. User confirms by clicking "Delete Forever"
4. System clears all configuration data
5. System clears all activity data
6. System clears all user data
7. System logs out the user
8. System displays success message "Your account has been removed permanently."
9. System redirects user to the Home page after 2 seconds

**Alternative Flow:**
- User can cancel deletion by clicking "Cancel"

**Postcondition:** User account and all associated data are permanently deleted

---

## Contact Configuration

### UC-008: Add Emergency Contact

**Actor:** Logged-in User  
**Precondition:** User is logged in and has less than 3 configured contacts  
**Main Flow:**
1. User navigates to Configure page via drawer menu
2. User fills in the contact form:
   - Recipient Name (required)
   - Recipient Number (required, 10 digits)
   - Message Interval (required, in hours)
   - Re-Reminder Interval (required, in minutes)
3. User clicks "Save Configuration" button
4. System validates the form data
5. System saves contact to the database
6. System logs the activity "Contact Added"
7. System displays success message "Configuration saved successfully."
8. System reloads the contact list

**Alternative Flow:**
- If maximum contact limit (3) is reached, system displays "Maximum Contact Limit Exceeded" warning
- If form validation fails, system displays "Please fill all fields."

**Postcondition:** Emergency contact is saved to the database

---

### UC-009: View Configured Contacts

**Actor:** Logged-in User  
**Precondition:** User is logged in  
**Main Flow:**
1. User navigates to Configure page via drawer menu
2. System loads all configured contacts from database
3. System displays contacts in an expandable card:
   - Contact count indicator (X of 3 contacts)
   - List of contacts with:
     - Contact name
     - Masked phone number (******XXXX)
     - Delete button
4. User can expand/collapse the contact list

**Postcondition:** User can view all configured contacts

---

### UC-010: Delete Contact

**Actor:** Logged-in User  
**Precondition:** User is logged in and has configured contacts  
**Main Flow:**
1. User navigates to Configure page via drawer menu
2. User expands the configured contacts section
3. User clicks the delete icon next to a contact
4. System displays delete confirmation dialog
5. User confirms by clicking "Remove"
6. System deletes contact from the database
7. System logs the activity "Contact Removed"
8. System reloads the contact list

**Alternative Flow:**
- User can cancel deletion by clicking "Cancel"

**Postcondition:** Contact is removed from the database

---

## Activity Tracking

### UC-011: View Activity History

**Actor:** Logged-in User  
**Precondition:** User is logged in  
**Main Flow:**
1. User navigates to Activity page via drawer menu
2. System loads all activities from database
3. System displays activities in a list with:
   - Activity heading
   - Activity description
   - Timestamp
   - Delete button for each activity
4. System shows activity count in the header
5. User can swipe left to delete individual activities

**Postcondition:** User can view all recorded activities

---

### UC-012: Delete Individual Activity

**Actor:** Logged-in User  
**Precondition:** User is logged in and has activities  
**Main Flow:**
1. User navigates to Activity page via drawer menu
2. User clicks the delete icon on an activity card
3. System displays delete confirmation dialog
4. User confirms by clicking "Delete"
5. System deletes the activity from the database
6. System displays success message "Activity deleted"
7. System reloads the activity list

**Alternative Flow:**
- User can swipe left on an activity card to delete it
- User can cancel deletion by clicking "Cancel"

**Postcondition:** Activity is removed from the database

---

### UC-013: Clear All Activities

**Actor:** Logged-in User  
**Precondition:** User is logged in and has activities  
**Main Flow:**
1. User navigates to Activity page via drawer menu
2. User clicks "Clear All" button at the bottom
3. System displays clear all confirmation dialog with warning
4. User confirms by clicking "Clear All"
5. System clears all activities from the database
6. System displays success message "All activities cleared"
7. System reloads the activity list (now empty)

**Alternative Flow:**
- User can cancel by clicking "Cancel"

**Postcondition:** All activities are removed from the database

---

## Messaging Methods

### UC-014: Send SMS

**Actor:** Logged-in User  
**Precondition:** User is logged in and has enabled SMS method  
**Main Flow:**
1. User navigates to Message Methods page via drawer menu
2. User enables the SMS toggle
3. User enters contact number (10 digits)
4. User enters message (minimum 5 characters)
5. User clicks "Send SMS" button
6. System validates the input
7. System sends SMS using the device's SIM card
8. System logs the activity "SMS Sent - Manual"
9. System displays success message

**Alternative Flow:**
- If contact number is not 10 digits, system displays "Contact number must be 10 digits only"
- If message is less than 5 characters, system displays "Message must be at least 5 characters"

**Postcondition:** SMS is sent to the recipient

---

### UC-015: Send Email

**Actor:** Logged-in User  
**Precondition:** User is logged in and has enabled Email method  
**Main Flow:**
1. User navigates to Message Methods page via drawer menu
2. User enables the Email toggle
3. User enters recipient email address
4. User enters email subject (minimum 3 characters)
5. User enters email content (minimum 5 characters)
6. User clicks "Send Email" button
7. System validates the input
8. System sends email using SMTP server
9. System logs the activity "Email Sent - Manual"
10. System displays success message "Email sent successfully!"

**Alternative Flow:**
- If email format is invalid, system displays "Please enter a valid email address"
- If subject is less than 3 characters, system displays "Subject must be at least 3 characters"
- If content is less than 5 characters, system displays "Content must be at least 5 characters"
- If authentication fails, system displays helpful error message with App Password instructions

**Postcondition:** Email is sent to the recipient

---

### UC-016: Share Location

**Actor:** Logged-in User  
**Precondition:** User is logged in and has enabled Location method  
**Main Flow:**
1. User navigates to Message Methods page via drawer menu
2. User enables the Location toggle
3. User clicks "Get Location" button
4. System requests location permission
5. System retrieves current GPS coordinates
6. System displays location information:
   - Latitude
   - Longitude
7. System shows success indicator with coordinates

**Alternative Flow:**
- If location permission is denied, system displays "Location permission must be granted to use this feature."
- If GPS is disabled, system displays "Location services are disabled."

**Postcondition:** User's current location is retrieved and displayed

---

### UC-017: Send WhatsApp Message

**Actor:** Logged-in User  
**Precondition:** User is logged in and has enabled WhatsApp method  
**Main Flow:**
1. User navigates to Message Methods page via drawer menu
2. User enables the WhatsApp toggle
3. User enters WhatsApp number (10 digits)
4. User enters message (minimum 5 characters)
5. User clicks "Send WhatsApp" button
6. System validates the input
7. System opens WhatsApp with pre-filled message
8. User can send the message through WhatsApp

**Alternative Flow:**
- If WhatsApp number is not 10 digits, system displays "WhatsApp number must be 10 digits only"
- If message is less than 5 characters, system displays "WhatsApp message must be at least 5 characters"

**Postcondition:** WhatsApp is opened with the pre-filled message

---

## Screen State Monitoring

### UC-018: Start Screen Tracking

**Actor:** Logged-in User  
**Precondition:** User is logged in  
**Main Flow:**
1. User navigates to Screen State Settings page via drawer menu
2. System displays current login status
3. User clicks "Start Process" button
4. System starts listening to screen state events
5. System displays "Screen Tracking: Active" status
6. System shows success message "Screen tracking started"

**Alternative Flow:**
- If user is not logged in, system displays "Please login to start tracking"

**Postcondition:** Screen state monitoring is active

---

### UC-019: Stop Screen Tracking

**Actor:** Logged-in User  
**Precondition:** Screen tracking is active  
**Main Flow:**
1. User navigates to Screen State Settings page via drawer menu
2. System displays "Screen Tracking: Active" status
3. User clicks "Stop Process" button
4. System stops listening to screen state events
5. System cancels any active inactivity timer
6. System displays "Screen Tracking: Inactive" status

**Postcondition:** Screen state monitoring is stopped

---

### UC-020: Automatic SMS on Inactivity

**Actor:** System (Automated)  
**Precondition:** Screen tracking is active and contacts are configured  
**Main Flow:**
1. System detects screen lock event (SCREEN_OFF)
2. System starts inactivity timer based on configured message interval
3. If screen remains locked for the configured duration:
   - System retrieves all configured contacts
   - System gets current GPS location
   - System sends automatic SMS to all contacts with location link
   - System logs the activity "SMS Sent - Automatic"
4. If screen is unlocked before timer expires:
   - System cancels the inactivity timer

**Alternative Flow:**
- If no contacts are configured, system uses default 10-second timer
- If location permission is denied, SMS is sent without location

**Postcondition:** Automatic SMS is sent to all configured contacts

---

## Theme Management

### UC-021: Toggle Dark Mode

**Actor:** Any User  
**Precondition:** None  
**Main Flow:**
1. User opens the drawer menu
2. User toggles the "Dark Mode" switch to ON
3. System applies dark theme to the entire application
4. System saves the theme preference to SharedPreferences
5. UI updates to dark colors immediately

**Postcondition:** Application theme is changed to dark mode

---

### UC-022: Toggle Light Mode

**Actor:** Any User  
**Precondition:** Dark mode is enabled  
**Main Flow:**
1. User opens the drawer menu
2. User toggles the "Dark Mode" switch to OFF
3. System applies light theme to the entire application
4. System saves the theme preference to SharedPreferences
5. UI updates to light colors immediately

**Postcondition:** Application theme is changed to light mode

---

## AI Assistant

### UC-023: Chat with AI Assistant

**Actor:** Any User  
**Precondition:** None  
**Main Flow:**
1. User clicks the floating action button (AI Assistant icon)
2. System opens the AI Assistant chat dialog
3. User types a message in the input field
4. User clicks the send button or presses Enter
5. System displays the user's message in a chat bubble
6. System generates an AI response (simulated)
7. System displays the AI response in a chat bubble
8. User can continue the conversation

**Features:**
- Chat history is maintained during the session
- Messages are displayed with timestamps
- Auto-scroll to the latest message
- User messages appear on the right side
- AI messages appear on the left side

**Postcondition:** User can have a conversation with the AI Assistant

---

## Navigation

### UC-024: Home Page Navigation

**Actor:** Any User  
**Precondition:** None  
**Main Flow:**
1. User clicks the "Home" item in the bottom navigation bar
2. System displays the Home page content
3. System shows welcome information and getting started guide

**Postcondition:** User is on the Home page

---

### UC-025: Help Page Navigation

**Actor:** Any User  
**Precondition:** None  
**Main Flow:**
1. User clicks the "Help" item in the bottom navigation bar
2. System displays the Help page content
3. System shows:
   - Getting Started guide
   - Features list
   - FAQs
   - Support contact information

**Postcondition:** User is on the Help page

---

### UC-026: About Page Navigation

**Actor:** Any User  
**Precondition:** None  
**Main Flow:**
1. User clicks the "About" item in the bottom navigation bar
2. System displays the About page content
3. System shows:
   - Application description
   - Parent company information (HRSJP)
   - Contact details
   - Address
   - Version information

**Postcondition:** User is on the About page

---

## Database Schema

### User Data Table
| Column | Type | Description |
|--------|------|-------------|
| id | INTEGER | Primary key, auto-increment |
| name | TEXT | User's full name |
| email | TEXT | User's email address |
| password | TEXT | User's password |
| role | TEXT | User's role |
| short_description | TEXT | User's bio/description |
| phone | TEXT | User's phone number |
| address | TEXT | User's address |
| status | TEXT | Account status (Active/Inactive) |
| created_at | TEXT | Account creation date |

### Configure Data Table
| Column | Type | Description |
|--------|------|-------------|
| id | INTEGER | Primary key, auto-increment |
| recipientName | TEXT | Contact's name |
| recipientNumber | TEXT | Contact's phone number |
| messageTime | TEXT | Message interval in hours |
| messageRetime | TEXT | Re-reminder interval in minutes |

### Activity Data Table
| Column | Type | Description |
|--------|------|-------------|
| id | INTEGER | Primary key, auto-increment |
| heading | TEXT | Activity title |
| description | TEXT | Activity description |
| time | TEXT | Activity timestamp |

---

## Technical Stack

- **Framework:** Flutter
- **State Management:** GetX, Provider
- **Database:** SQLite (sqflite)
- **Local Storage:** SharedPreferences
- **Location Services:** Geolocator
- **SMS:** sms_sender
- **Email:** mailer
- **WhatsApp:** url_launcher
- **Screen State:** screen_state
- **UI Components:** another_flushbar

---

## Version History

| Version | Date | Description |
|---------|------|-------------|
| 1.0.0 | 01-01-2026 | Initial release |
| 2.0.0 | 30-03-2026 | Release 2 |

---

**Developed by HRSJP**  
**Contact:** support@hrsjp.com | +91 99786 31123  
**Address:** 123, Pragya Tower, Gift City, 378474, GJ INDIA