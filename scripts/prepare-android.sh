#!/usr/bin/env bash
# Ajusta el proyecto Android generado por Capacitor: íconos, permisos y número de versión.
set -euo pipefail
RES=android/app/src/main/res
cp -r resources/android/mipmap-* "$RES"/
rm -rf "$RES"/mipmap-anydpi-v26
mkdir -p "$RES"/drawable
cp resources/android/drawable/ic_stat_pill.xml "$RES"/drawable/
mkdir -p "$RES"/raw
cp resources/android/raw/*.wav "$RES"/raw/

MANIFEST=android/app/src/main/AndroidManifest.xml
for perm in POST_NOTIFICATIONS SCHEDULE_EXACT_ALARM USE_EXACT_ALARM REQUEST_IGNORE_BATTERY_OPTIMIZATIONS RECEIVE_BOOT_COMPLETED VIBRATE WAKE_LOCK; do
  grep -q "android.permission.$perm\"" "$MANIFEST" || \
    sed -i "s|</manifest>|    <uses-permission android:name=\"android.permission.$perm\" />\n</manifest>|" "$MANIFEST"
done

# Pantalla principal con el plugin "Ajustes" (revisa alarmas exactas y ahorro de batería).
JAVA=android/app/src/main/java/com/familia/medicinasmama
mkdir -p "$JAVA"
cp resources/android/java/*.java "$JAVA"/

# Cada toma se programa como alarma de reloj (setAlarmClock): Android la deja sonar
# con el teléfono bloqueado y en reposo, igual que el despertador.
LNM=$(find node_modules/@capacitor/local-notifications/android -name LocalNotificationManager.java)
python3 - "$LNM" <<'PY'
import sys
p = sys.argv[1]; s = open(p).read()
old = "alarmManager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, trigger, pendingIntent);"
new = ("Intent abrirApp = context.getPackageManager().getLaunchIntentForPackage(context.getPackageName());\n"
       "                PendingIntent mostrar = PendingIntent.getActivity(context, 0, abrirApp, PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT);\n"
       "                alarmManager.setAlarmClock(new AlarmManager.AlarmClockInfo(trigger, mostrar), pendingIntent);")
if new not in s:
    assert s.count(old) == 1, "no encontré setExactAndAllowWhileIdle en el plugin"
    s = s.replace(old, new); open(p, "w").write(s)
print("Alarmas de reloj activadas en", p)
PY
grep -q "setAlarmClock" "$LNM"

# Firma fija: todas las versiones usan la misma llave para poder instalarse encima.
cat >> android/app/build.gradle <<'GRADLE'

android {
    signingConfigs {
        debug {
            storeFile file("${rootDir}/../keystore/debug.keystore")
            storePassword "android"
            keyAlias "androiddebugkey"
            keyPassword "android"
        }
    }
    buildTypes {
        debug {
            signingConfig signingConfigs.debug
        }
    }
}
GRADLE

RUN="${GITHUB_RUN_NUMBER:-1}"
sed -i "s/versionCode [0-9]\+/versionCode $RUN/; s/versionName \"[^\"]*\"/versionName \"1.0.$RUN\"/" android/app/build.gradle
echo "Android listo: versión 1.0.$RUN"
