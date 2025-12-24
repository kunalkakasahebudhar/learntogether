# Fixing withOpacity Deprecation Issues

## Issue
Flutter 3.38.5 has deprecated the `withOpacity()` method on Color. We need to replace all instances with `withValues(alpha: value)`.

## Solution
Replace all instances of:
```dart
Colors.white.withOpacity(0.3)
```

With:
```dart
Colors.white.withValues(alpha: 0.3)
```

## Files to Fix
Based on the analysis, we have 117 issues across multiple files. The main files affected are:
- lib/shared/widgets/animated_widgets.dart
- lib/screens/study/upload_notes/upload_notes_screen.dart
- lib/screens/study/join_room/join_room_screen.dart
- lib/screens/study/create_room/create_room_screen.dart
- lib/screens/notifications/notifications_screen.dart
- lib/screens/profile/profile_screen.dart
- lib/screens/meetings/meetings_screen.dart
- lib/screens/messages/chat_detail_screen.dart
- And many more...

## Migration Steps
1. Use find and replace to change all `.withOpacity(` to `.withValues(alpha: `
2. Verify the changes compile correctly
3. Run flutter analyze to ensure all issues are resolved
