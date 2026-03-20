# Flutter
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Google Play Core (not needed for APK builds, only Play Store)
-dontwarn com.google.android.play.core.**
-keep class com.google.android.play.core.** { *; }

# Jitsi Meet
-keep class org.jitsi.** { *; }
-keep class org.webrtc.** { *; }

# Facebook / Fresco (used by Jitsi/React Native)
-dontwarn com.facebook.imagepipeline.nativecode.WebpTranscoder
-keep class com.facebook.** { *; }
-keep class com.facebook.imagepipeline.** { *; }

# React Native (used by Jitsi)
-keep class com.facebook.react.** { *; }
-dontwarn com.facebook.react.**

# Firebase
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**

# Agora
-keep class io.agora.** { *; }
-dontwarn io.agora.**
