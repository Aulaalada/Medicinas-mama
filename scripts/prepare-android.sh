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
for perm in POST_NOTIFICATIONS SCHEDULE_EXACT_ALARM RECEIVE_BOOT_COMPLETED VIBRATE WAKE_LOCK; do
  grep -q "android.permission.$perm\"" "$MANIFEST" || \
    sed -i "s|</manifest>|    <uses-permission android:name=\"android.permission.$perm\" />\n</manifest>|" "$MANIFEST"
done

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
