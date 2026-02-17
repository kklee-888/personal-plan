# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Google ML Kit
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_text_common.** { *; }

# Syncfusion
-keep class com.syncfusion.** { *; }

# File Picker
-keep class com.mr.flutter.plugin.filepicker.** { *; }

# Image Picker
-keep class com.baseflow.imagepicker.** { *; }

# JNI
-keepattributes Signature,Exceptions,InnerClasses
-keepattributes *Annotation*
-keepattributes SourceFile,LineNumberTable

# Don't warn on missing optional bits or non-fatal issues
-dontwarn com.google.android.gms.**
-dontwarn com.google.mlkit.**
-dontwarn com.google.android.play.core.**
-dontwarn io.flutter.embedding.engine.deferredcomponents.**
-dontwarn com.syncfusion.**
-dontwarn androidx.**
-dontwarn okio.**
-dontwarn javax.annotation.**
-dontwarn org.checkerframework.**
-dontwarn org.apache.**
-dontwarn org.bouncycastle.**
-dontwarn com.google.errorprone.annotations.**

# Syncfusion specific
-keep class com.syncfusion.** { *; }

# Google Play Services / ML Kit
-keep class com.google.android.gms.** { *; }
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.libraries.barhopper.** { *; }
-keep class com.google.android.libraries.code.scanner.** { *; }
