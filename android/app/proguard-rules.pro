# Configuration ProGuard pour Nuuans

# Conserver les classes annotées avec @Keep
-keep class android.support.annotation.Keep
-keep @android.support.annotation.Keep class * {*;}
-keepclasseswithmembers class * {
    @android.support.annotation.Keep <methods>;
}
-keepclasseswithmembers class * {
    @android.support.annotation.Keep <fields>;
}
-keepclasseswithmembers class * {
    @android.support.annotation.Keep <init>(...);
}

# ML Kit
-keep class com.google.mlkit.** { *; }
-keep class com.google.firebase.ml.** { *; }
-keep class com.google.android.gms.** { *; }
-keep class com.google.firebase.** { *; }

# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# GSON
-keepattributes Signature
-keepattributes *Annotation*
-keep class sun.misc.Unsafe { *; }
-keep class com.google.gson.** { *; }
-keep class com.google.gson.stream.** { *; }

# Support library
-keep class android.support.v4.app.** { *; }
-keep interface android.support.v4.app.** { *; }
-keep class androidx.** { *; }
-keep interface androidx.** { *; }

# Pour le débogage
-keepattributes SourceFile,LineNumberTable
-keep public class * extends java.lang.Exception

# Éviter l'obfuscation des classes Flutter
-keep class io.flutter.plugin.editing.** { *; }

# Conserver les classes natives
-keepclasseswithmembernames class * {
    native <methods>;
}

# Conserver les classes de ressources
-keepclassmembers class **.R$* {
    public static <fields>;
}

# Conserver les classes de vue personnalisées
-keep public class * extends android.view.View {
    public <init>(android.content.Context);
    public <init>(android.content.Context, android.util.AttributeSet);
    public <init>(android.content.Context, android.util.AttributeSet, int);
    public void set*(...);
}

# Conserver les classes de service
-keepclassmembers class * extends android.app.Service {
    public <init>();
    public void onCreate();
    public void onStartCommand(android.content.Intent, int, int);
    public android.os.IBinder onBind(android.content.Intent);
    public boolean onUnbind(android.content.Intent);
    public void onRebind(android.content.Intent);
    public void onDestroy();
}

# Conserver les classes de récepteur de diffusion
-keepclassmembers class * extends android.content.BroadcastReceiver {
    public <init>();
    public void onReceive(android.content.Context, android.content.Intent);
}

# Conserver les classes d'activité
-keep public class * extends android.app.Activity {
    public void *(android.view.View);
    public <init>(android.content.Context);
}

# Conserver les classes de fournisseur de contenu
-keep class * extends android.content.ContentProvider {
    public <init>();
    public void attachInfo(android.content.Context, android.content.pm.ProviderInfo);
}

# Conserver les classes de base de données SQLite
-keep class * extends android.database.sqlite.SQLiteOpenHelper {
    public <init>(android.content.Context, java.lang.String, 
                 android.database.sqlite.SQLiteDatabase$CursorFactory, int);
    public void onCreate(android.database.sqlite.SQLiteDatabase);
    public void onUpgrade(android.database.sqlite.SQLiteDatabase, int, int);
}

# Éviter les avertissements sur les méthodes natives
-keepclasseswithmembernames class * {
    native <methods>;
}
