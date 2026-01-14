# --- SAFE FLUTTER NOTIFICATION RULES ---

# 1. Keep the entire Flutter Local Notifications plugin
# This wild card covers the Receivers, the BootReceiver, and the Service.
-keep class com.dexterous.flutterlocalnotifications.** { *; }

# 2. Keep standard Android Lifecycle classes
-keep class androidx.lifecycle.** { *; }

# 3. Keep Android Core classes (Prevents "Resource Not Found" crashes)
-keep class androidx.core.app.** { *; }
-keep class androidx.core.graphics.drawable.** { *; }

# 4. If you use Gson (common internal dependency)
-keep class com.google.gson.** { *; }

# 5. Prevent warnings from stopping the build
-dontwarn com.dexterous.flutterlocalnotifications.**