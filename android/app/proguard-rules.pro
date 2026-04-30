# 1. Prevent obfuscation of Flutter internal engine classes
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }

# 2. Prevent GetX from being stripped or renamed
-keep class com.getx.** { *; }
-keep class com.get.** { *; }
-keep class com.get.get_core.** { *; }

# 3. Keep your AppData and SessionManager (Very Important)
-keep class com.indus.vtx_new.AppData.** { *; }

# 4. Keep your Data Models (CRITICAL for JSON mapping)
-keep class com.indus.vtx_new.Model.** { *; }

# 5. Keep GSON/JSON Serialization classes
-keep class com.google.gson.** { *; }
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}

# 6. General Android/Flutter rules
-dontwarn io.flutter.embedding.**
-ignorewarnings