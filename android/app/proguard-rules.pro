# Flutter
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
# Hive
-keep class * extends io.hive.** { *; }
-keep @io.hive.annotations.** class *
# WorkManager
-keep class androidx.work.** { *; }
# Kotlin
-keep class kotlin.** { *; }
-keepclassmembers class ** { @kotlin.Metadata *; }
# Security
-keep class com.payzap.app.** { *; }
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile
