# Campus Connect

A Flutter app for managing campus clubs and events with Firebase Authentication and Firestore.

## Features

- **Firebase Authentication**: Login/Sign up with email and password
- **User Profiles**: Store user data (name, email, role, joined clubs, registered events) in Firestore
- **Role-based Access**: Student and Coordinator roles
- **Clubs Management**: Browse, search, filter, and join/leave clubs
- **Events Management**: View upcoming events and register
- **Coordinator Features**: Create and manage events (UI ready)

## Setup Instructions

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Firebase Configuration

1. Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
2. Enable Authentication (Email/Password)
3. Create a Firestore database
4. Install FlutterFire CLI:
   ```bash
   dart pub global activate flutterfire_cli
   ```
5. Configure Firebase for your app:
   ```bash
   flutterfire configure
   ```
   This will generate the `lib/firebase_options.dart` file with your Firebase configuration.

### 3. Firestore Collections Structure

The app expects the following Firestore collections:

#### `users` collection
- Document ID: User UID
- Fields:
  - `name` (string)
  - `email` (string)
  - `role` (string): "Student" or "Coordinator"
  - `joinedClubs` (array of strings): Club IDs
  - `registeredEvents` (array of strings): Event IDs

#### `clubs` collection
- Document ID: Auto-generated
- Fields:
  - `name` (string)
  - `category` (string)
  - `members` (array of strings): User UIDs
  - `description` (string, optional)
  - `imageUrl` (string, optional)

#### `events` collection
- Document ID: Auto-generated
- Fields:
  - `name` (string)
  - `description` (string)
  - `date` (timestamp)
  - `location` (string)
  - `clubId` (string, optional)
  - `registeredUsers` (array of strings): User UIDs
  - `imageUrl` (string, optional)

### 4. Firestore Indexes

Create a composite index for the `events` collection:
- Collection: `events`
- Fields: `date` (Ascending), `date` (Ascending)
- Query scope: Collection

Or use the Firebase Console to create the index when you first run a query that requires it.

### 5. Run the App

```bash
flutter run
```

## App Structure

- `lib/main.dart`: App entry point
- `lib/models/`: Data models (UserModel, ClubModel, EventModel)
- `lib/services/`: Firebase service and CurrentUser singleton
- `lib/screens/`: All app screens
  - `splash_screen.dart`: Initial screen with 2s delay
  - `login_screen.dart`: Login/Sign up with role selection
  - `bottom_nav.dart`: Bottom navigation with 4 tabs
  - `home_screen.dart`: Shows stats and upcoming events
  - `clubs_screen.dart`: Browse and search clubs
  - `events_screen.dart`: View all events
  - `profile_screen.dart`: User profile and logout
  - `club_details_screen.dart`: Club details page

## Notes

- The app uses `CurrentUser.data` globally to access user information
- All Firestore operations use StreamBuilder for real-time updates
- Null-safety checks are implemented throughout
- UI design remains unchanged from original requirements

