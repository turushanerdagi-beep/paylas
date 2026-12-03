# Reklam SDK'si WorkManager kullanir; Room veritabani sinifi kucultmede silinince uygulama acilista coker.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class androidx.work.** { *; }
-keep class androidx.room.** { *; }
-dontwarn androidx.work.**
