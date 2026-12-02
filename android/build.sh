#!/usr/bin/env bash
# Build SOLRA.apk without Gradle. Needs ANDROID_HOME with platforms;android-34 and build-tools;34.0.0, plus a JDK.
# With JDK 21, also set R8_JAR to r8-8.5.35.jar from Google Maven (com.android.tools:r8:8.5.35).
set -euo pipefail
cd "$(dirname "$0")"
SDK=${ANDROID_HOME:?set ANDROID_HOME}; BT=$SDK/build-tools/34.0.0; JAR=$SDK/platforms/android-34/android.jar
rm -rf build && mkdir -p build/res build/classes build/dex
$BT/aapt2 compile --dir res -o build/res/
$BT/aapt2 link -o build/base.apk -I "$JAR" --manifest AndroidManifest.xml -A assets --java build/gen --min-sdk-version 24 --target-sdk-version 34 build/res/*.flat
javac --release 8 -classpath "$JAR" -d build/classes $(find src build/gen -name '*.java')
(cd build/classes && jar cf ../classes.jar .)
# d8 in build-tools 34 crashes on inner classes compiled by JDK 21; set R8_JAR to a newer r8 jar (e.g. 8.5.35) to use it instead
if [ -n "${R8_JAR:-}" ]; then D8="java -cp $R8_JAR com.android.tools.r8.D8"; else D8="$BT/d8"; fi
$D8 --min-api 24 --lib "$JAR" --output build/dex build/classes.jar
cp build/base.apk build/unsigned.apk && (cd build/dex && zip -q ../unsigned.apk classes.dex)
$BT/zipalign -f 4 build/unsigned.apk build/aligned.apk
[ -f solra.keystore ] || keytool -genkeypair -keystore solra.keystore -alias solra -keyalg RSA -keysize 2048 -validity 10000 -storepass solra123 -keypass solra123 -dname "CN=SOLRA" >/dev/null 2>&1
$BT/apksigner sign --ks solra.keystore --ks-pass pass:solra123 --key-pass pass:solra123 --out SOLRA.apk build/aligned.apk
$BT/apksigner verify SOLRA.apk && ls -lh SOLRA.apk
