# Scheduled notifications are stored as JSON and read back by type.
-keepattributes Signature,*Annotation*
-keep class com.dexterous.** { *; }
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
