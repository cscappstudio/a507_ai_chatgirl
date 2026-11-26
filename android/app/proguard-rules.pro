# Match previous proguard-android.txt behavior under AGP 9 R8
-dontoptimize

# Flutter wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# Firebase ComponentRegistrar & SDKs (prevent stripping no-arg constructors)
-keep class * implements com.google.firebase.components.ComponentRegistrar {
    <init>();
    *;
}
-keepclassmembers class * implements com.google.firebase.components.ComponentRegistrar {
    <init>();
}
-keep class com.google.firebase.** { *; }

# Native ad factories & app classes
-keep class com.aichat.aidreamgirl.lovechat.** { *; }

# Realm, Adjust, Gson
-keep class io.realm.** { *; }
-keep class com.adjust.sdk.** { *; }
-keepattributes Signature,InnerClasses,EnclosingMethod,*Annotation*

# Google Play Billing & GMS
-keep class com.android.vending.billing.** { *; }
-keep class com.android.billingclient.** { *; }
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**

# Mediation & Ad SDKs
-keep class com.google.ads.mediation.** { *; }
-keep class com.ironsource.** { *; }
-keep class com.unity3d.** { *; }
-keep class com.facebook.ads.** { *; }
-keep class com.applovin.** { *; }
-keep class com.bytedance.sdk.** { *; }
-keep class com.mbridge.** { *; }
-keep class com.pubscale.** { *; }
-dontwarn com.ironsource.**
-dontwarn com.applovin.**
-dontwarn com.bytedance.**
-dontwarn com.mbridge.**
-dontwarn com.facebook.ads.**
-dontwarn com.pubscale.**
