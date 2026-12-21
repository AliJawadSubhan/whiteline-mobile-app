# Keep all Paymob SDK classes — several response models (Souhoola, Valu, etc.)
# are loaded reflectively from the nav graph, not referenced directly in code.
-keep class com.paymob.paymob_sdk.** { *; }
-keepnames class com.paymob.paymob_sdk.** { *; }
-keepclassmembers class com.paymob.paymob_sdk.** { *; }

# Navigation Component safe-args / NavArgs classes
-keep class * extends androidx.navigation.NavArgs { *; }

# Parcelable CREATOR fields (common with nav args / response models)
-keepclassmembers class * implements android.os.Parcelable {
    public static final ** CREATOR;
}

# Gson/Moshi-style model fields if Paymob uses reflection-based JSON parsing
-keepattributes Signature, InnerClasses, EnclosingMethod
-keepattributes RuntimeVisibleAnnotations, AnnotationDefault