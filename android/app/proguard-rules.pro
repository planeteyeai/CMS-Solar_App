# Add project specific ProGuard rules here.
# By default, the flags in this file are appended to flags specified
# in /usr/local/Cellar/android-sdk/24.3.3/tools/proguard/proguard-android.txt

## Flutter wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

## Firebase
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.firebase.**
-dontwarn com.google.android.gms.**

## Mixpanel
-keep class com.mixpanel.** { *; }
-dontwarn com.mixpanel.**

## Gson (used by HTTP)
-keepattributes Signature
-keepattributes *Annotation*
-dontwarn sun.misc.**
-keep class com.google.gson.** { *; }
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer

## OkHttp & Retrofit (if used)
-dontwarn okhttp3.**
-dontwarn okio.**
-dontwarn javax.annotation.**
-keepnames class okhttp3.internal.publicsuffix.PublicSuffixDatabase

## Image Picker
-keep class androidx.lifecycle.** { *; }

## Geolocator
-keep class com.baseflow.geolocator.** { *; }

## Video Player
-keep class io.flutter.plugins.videoplayer.** { *; }

## Play Core - suppress warnings for unused classes
-dontwarn com.google.android.play.core.**
-keep class com.google.android.play.core.** { *; }

## General Android
-keep class androidx.** { *; }
-keep interface androidx.** { *; }
-dontwarn androidx.**
