# LearnTogether: Project Full Information

## 1. Project Overview
**LearnTogether** is a collaborative study platform designed to bring students and learners together. It focuses on peer-to-peer learning, resource sharing, and organized study sessions. The app is built with a premium UI/UX, featuring smooth animations and a responsive design.

---

## 2. Technical Folder Structure
The project follows a clean, modular architecture using **Provider** for state management:

*   **`lib/core/`**: Core utilities like `ResponsiveHelper` (for adaptive layouts) and theme constants.
*   **`lib/models/`**: Data structures defining objects like `UserProfile`, `StudyRoom`, `Message`, and `Meeting`.
*   **`lib/providers/`**: The logic layer managing app state (e.g., Auth, Chat, Meetings, Profile).
*   **`lib/screens/`**: Organized by feature:
    *   `auth/`: Login, Signup, and Verification flows.
    *   `home/`: Main dashboard and quick navigation.
    *   `messages/`: Direct and group messaging interfaces.
    *   `meetings/`: Scheduling and calendar views.
    *   `profile/`: User profile, statistics, and settings.
*   **`lib/services/`**: Services for Navigation, Local Storage, and Local Notifications.
*   **`lib/shared/`**: Reusable UI components and premium animation widgets.

---

## 3. Key Features & Modules

### A. Professional UI & Animations
- **Premium Feel**: Uses `flutter_animate` for smooth element transitions.
- **Micro-interactions**: Dedicated animations for cards, buttons, and list items.

### B. Communication Hub
- **Direct Messaging**: 1-on-1 private conversations.
- **Group Chats**: Dedicated spaces for Study Rooms.
- **Online Status**: Real-time presence indicators.

### C. Academic & Productivity Tools
- **Study Rooms**: Subject-specific collaborative environments.
- **Meetings**: Calendar-integrated session scheduling.
- **Focus Mode**: Tools like Pomodoro timers to enhance concentration.
- **Resource Sharing**: Repository for notes and study materials.

### D. Progress Tracking & Gamification
- **Visual Analytics**: Weekly study progress charts using `fl_chart`.
- **Achievements**: Reward system for consistent participation.
- **Streaks**: Daily activity tracking.

---

## 4. Technology Stack
- **Framework**: Flutter (Dart)
- **State Management**: Provider
- **Local Storage**: Storage Service (SharedPreferences)
- **Typography**: Google Fonts (Outfit, Inter)
- **Graphs**: FL Chart
- **Animations**: Flutter Animate & Staggered Animations

---

## 5. Vision & Roadmap
The app is currently in a high-fidelity functional prototype stage. Future milestones include:
- **Firebase Integration**: Real-time data persistence and Cloud Messaging.
- **Live Video Integration**: Jitsi or Agora for real-time study sessions.
- **AI Study Assistant**: Personalized recommendations for study material.
