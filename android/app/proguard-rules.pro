# R8 / ProGuard Obfuscation & Security Rules for LakonApp

# Keep Flutter engine & embedding classes
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugins.** { *; }

# Suppress missing-class errors for optional Play Store deferred components referenced by Flutter embedding
-dontwarn com.google.android.play.core.**

# Keep MainActivity entry point
-keep class com.example.project_jawa.MainActivity { *; }

# Keep Google Sign-In, Play Services & Credential Manager
-keep class com.google.android.gms.** { *; }
-keep class androidx.credentials.** { *; }
-keep class com.google.android.libraries.identity.googleid.** { *; }
-dontwarn com.google.android.gms.**
-dontwarn androidx.credentials.**

# Keep Video Player (ExoPlayer / Media3)
-keep class androidx.media3.** { *; }
-keep class com.google.android.exoplayer2.** { *; }
-dontwarn androidx.media3.**
-dontwarn com.google.android.exoplayer2.**

# Keep WebView JavaScript bridge methods
-keepattributes *Annotation*
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}

# Keep Dart JNI bridge classes
-keep class com.github.dart_lang.jni.** { *; }
-dontwarn com.github.dart_lang.jni.**

# Repackage & flatten obfuscated classes
-repackageclasses 'o'
-allowaccessmodification
-renamesourcefileattribute SourceFile
-keepattributes SourceFile,LineNumberTable

# Strip verbose, debug, and info Android log calls in release builds
-assumenosideeffects class android.util.Log {
    public static boolean isLoggable(java.lang.String, int);
    public static int v(...);
    public static int i(...);
    public static int d(...);
}

# Ignore benign warnings from optional JVM/Conscrypt dependencies
-dontwarn javax.annotation.**
-dontwarn javax.naming.**
-dontwarn sun.misc.Unsafe
-dontwarn org.conscrypt.**
-dontwarn com.google.errorprone.annotations.**
