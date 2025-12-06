# LearnTogether 📚

A Flutter educational app for collaborative learning with real-time features.

## 🎯 Features

- **Authentication** - Login, Register, Interest Selection
- **Study Rooms** - Collaborative study sessions with timer
- **Chat System** - 1-1 and group messaging
- **Voice/Video Calls** - Real-time communication
- **Resource Sharing** - Upload and share educational materials
- **User Profiles** - Manage your learning profile

---

## 📁 Project Structure

```
lib/
├── main.dart                    # App entry point
├── app.dart                     # MaterialApp configuration (currently not used)
│
├── config/                      # Global configuration
│   ├── app_routes.dart          # Route name constants
│   ├── app_theme.dart           # Light/Dark theme definitions
│   └── app_constants.dart       # App-wide constants (strings, durations)
│
├── core/                        # Core utilities
│   ├── widgets/
│   │   └── app_loader.dart      # Reusable loading indicator
│   ├── errors/
│   │   └── app_exceptions.dart  # Custom exception classes
│   └── utils/
│       ├── validators.dart      # Form validators (email, password, phone)
│       └── logger.dart          # Debug logging utility
│
├── shared/                      # Shared components
│   ├── widgets/
│   │   ├── primary_button.dart  # Styled button with loading state
│   │   ├── app_text_field.dart  # Styled input field with validation
│   │   ├── app_scaffold.dart    # Consistent scaffold wrapper
│   │   └── empty_state.dart     # "No data" placeholder widget
│   └── models/
│       └── basic_user_model.dart # Basic user data model
│
├── services/                    # App-wide services
│   ├── navigation_service.dart  # Global navigation helper
│   ├── storage_service.dart     # Local storage (SharedPreferences/Hive)
│   └── notification_service.dart # Push notifications (Firebase)
│
├── screens/                     # Feature screens
│   └── auth/
│       └── screens/
│           └── splash_screen.dart # App splash screen
│
└── features/                    # Feature modules (legacy structure)
    ├── auth/                    # Authentication
    │   ├── screens/
    │   │   ├── splash_screen.dart
    │   │   ├── login_screen.dart
    │   │   ├── register_screen.dart
    │   │   └── choose_interests_screen.dart
    │   ├── models/
    │   │   └── user_model.dart
    │   └── services/
    │       └── auth_service.dart
    │
    ├── home/                    # Home dashboard
    │   ├── screens/
    │   │   └── home_screen.dart
    │   └── widgets/
    │       ├── home_header.dart
    │       └── home_quick_actions.dart
    │
    ├── chats/                   # Messaging system
    │   ├── screens/
    │   │   ├── chats_list_screen.dart
    │   │   ├── chat_screen.dart
    │   │   └── group_chat_screen.dart
    │   ├── widgets/
    │   │   ├── chat_message_bubble.dart
    │   │   ├── chat_input_field.dart
    │   │   └── chat_app_bar.dart
    │   ├── models/
    │   │   ├── chat_user.dart
    │   │   ├── message_model.dart
    │   │   └── group_model.dart
    │   └── services/
    │       └── chat_service.dart
    │
    ├── calls/                   # Voice/Video calls
    │   ├── screens/
    │   │   ├── incoming_call_screen.dart
    │   │   └── ongoing_call_screen.dart
    │   ├── models/
    │   │   └── call_model.dart
    │   └── services/
    │       └── call_service.dart
    │
    ├── study_rooms/             # Collaborative study
    │   ├── screens/
    │   │   ├── study_rooms_list_screen.dart
    │   │   └── study_room_detail_screen.dart
    │   ├── widgets/
    │   │   ├── study_room_card.dart
    │   │   └── study_timer_widget.dart
    │   ├── models/
    │   │   ├── study_room_model.dart
    │   │   └── participant_model.dart
    │   └── services/
    │       └── study_room_service.dart
    │
    ├── resources/               # Educational resources
    │   ├── screens/
    │   │   ├── resources_list_screen.dart
    │   │   └── pdf_viewer_screen.dart
    │   ├── widgets/
    │   │   └── resource_item_tile.dart
    │   ├── models/
    │   │   └── resource_model.dart
    │   └── services/
    │       └── resources_service.dart
    │
    ├── profile/                 # User profile
    │   ├── screens/
    │   │   ├── my_profile_screen.dart
    │   │   └── edit_profile_screen.dart
    │   ├── widgets/
    │   │   └── profile_header.dart
    │   └── services/
    │       └── profile_service.dart
    │
    └── settings/                # App settings
        ├── screens/
        │   └── settings_screen.dart
        └── widgets/
            └── settings_tile.dart
```

---

## 🏗️ Architecture

### **Layer Structure**

1. **Config Layer** - Routes, themes, constants
2. **Core Layer** - Reusable utilities, widgets, error handling
3. **Shared Layer** - Common widgets and models used across features
4. **Services Layer** - App-wide services (navigation, storage, notifications)
5. **Features Layer** - Feature-based modules with screens, widgets, models, and services

### **Design Pattern**

- **Feature-based architecture** - Each feature is self-contained
- **Separation of concerns** - UI, business logic, and data are separated
- **Singleton services** - Services use singleton pattern for global access
- **Model-based data** - JSON serialization for all data models

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.0+)
- Dart SDK (3.0+)

### Installation

```bash
# Clone the repository
git clone <repository-url>

# Navigate to project directory
cd learntogether

# Get dependencies
flutter pub get

# Run the app
flutter run
```

### Running Tests

```bash
flutter test
```

---

## 📦 Key Components

### **Config**
- `app_routes.dart` - Centralized route management
- `app_theme.dart` - Light/Dark theme configuration
- `app_constants.dart` - App-wide constants

### **Core Utilities**
- `validators.dart` - Email, password, phone validation
- `logger.dart` - Debug logging
- `app_loader.dart` - Loading indicator widget
- `app_exceptions.dart` - Custom exception handling

### **Shared Widgets**
- `primary_button.dart` - Styled button with loading state
- `app_text_field.dart` - Form input with validation
- `app_scaffold.dart` - Consistent app bar styling
- `empty_state.dart` - Empty state placeholder

### **Services**
- `navigation_service.dart` - Global navigation
- `storage_service.dart` - Local data persistence
- `notification_service.dart` - Push notifications

---

## 🎨 Features Overview

### **Authentication**
- Splash screen with auto-navigation
- Email/password login
- User registration with validation
- Interest selection with chips

### **Home Dashboard**
- User greeting header
- Quick action cards (Chats, Study Rooms, Resources)
- Recent activity feed

### **Chat System**
- Chat list with search
- 1-1 messaging with bubbles
- Group chat with member count
- Message timestamps
- Online/offline status

### **Voice/Video Calls**
- Incoming call screen (accept/decline)
- Ongoing call controls (mute, speaker, video)
- WebRTC integration (placeholder)

### **Study Rooms**
- Browse available study rooms
- Join/create study rooms
- Study timer (start/pause/reset)
- Participant list with status

### **Resources**
- Upload educational materials
- Browse resources by subject
- PDF viewer integration
- Download/share resources

### **Profile**
- View profile with statistics
- Edit profile information
- Avatar upload
- Study hours tracking

### **Settings**
- Notifications toggle
- Dark mode support
- Sound preferences
- Privacy policy & terms

---

## 🔧 Current Status

✅ **Completed:**
- Project structure setup
- Config, core, and shared layers
- All feature screens (60+ files)
- Models with JSON serialization
- Service placeholders
- Basic widget tests

⏳ **Pending:**
- Backend API integration
- State management (Provider/Riverpod/Bloc)
- Firebase integration
- WebRTC for calls
- PDF viewer package
- Push notifications
- Localization (EN/HI/MR)

---

## 📝 Notes

- All services have `TODO` comments for backend integration
- Models include `fromJson` and `toJson` methods
- Widgets follow Material Design guidelines
- Code is organized for scalability
- Ready for production deployment after backend integration

---

## 👨‍💻 Development

### Code Style
- Follow Flutter/Dart style guide
- Use meaningful variable names
- Add comments for complex logic
- Keep widgets small and focused

### File Naming
- Use snake_case for file names
- Suffix with type (e.g., `_screen.dart`, `_widget.dart`, `_model.dart`)

### Git Workflow
- Create feature branches
- Write descriptive commit messages
- Test before pushing

---

## 📄 License

This project is licensed under the MIT License.

---

## 🤝 Contributing

Contributions are welcome! Please follow the existing code structure and style.

---

**Built with ❤️ using Flutter**
