-keep class java.lang.ref.** { *; }
-keep class com.t2h2soft.back_in_249.MyFirebaseMessagingService { *; }
-keepattributes *Annotation*
-dontwarn java.lang.ref.**
-keep class org.mockito.** { *; }
-dontwarn org.mockito.**
# Room (used by WorkManager) creates its generated *_Impl classes reflectively
# via the no-arg constructor; R8 full mode strips it without this rule and the
# app crashes at startup ("Failed to create an instance of WorkDatabase").
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class androidx.work.impl.WorkDatabase_Impl { <init>(); }
