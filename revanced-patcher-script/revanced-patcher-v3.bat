@echo off
setlocal EnableDelayedExpansion
pushd "%~dp0"

set "CLI_JAR="
for %%F in (revanced-cli*.jar) do if exist "%%~fF" if not defined CLI_JAR set "CLI_JAR=%%~nxF"
set "PATCH_BUNDLE="
for %%F in (revanced-patches*.jar) do if exist "%%~fF" if not defined PATCH_BUNDLE set "PATCH_BUNDLE=%%~nxF"
set "INTEGRATIONS="
for %%F in (revanced-integrations*.apk) do if exist "%%~fF" if not defined INTEGRATIONS set "INTEGRATIONS=%%~nxF"
set "YOUTUBE_APK="
for %%F in (com.google.android.youtube*.apk) do if exist "%%~fF" if not defined YOUTUBE_APK set "YOUTUBE_APK=%%~nxF"
set "TWITCH_APK="
for %%F in (tv.twitch.android.app*.apk) do if exist "%%~fF" if not defined TWITCH_APK set "TWITCH_APK=%%~nxF"

java -jar "!CLI_JAR!" ^
    -a "!YOUTUBE_APK!" ^
    -o youtube_revanced.apk ^
    -b "!PATCH_BUNDLE!" ^
    -m "!INTEGRATIONS!" ^
    -e swipe-controls ^
    -e hide-autoplay-button ^
    -e always-autorepeat ^
    -e downloads
if errorlevel 1 goto :error
call :sign youtube_revanced.apk youtube_revanced_signed.apk
if errorlevel 1 goto :error

java -jar "!CLI_JAR!" -a "!TWITCH_APK!" -o twitch_revanced.apk -b "!PATCH_BUNDLE!" -m "!INTEGRATIONS!" -e show-deleted-messages -i change-package-name
if errorlevel 1 goto :error
call :sign twitch_revanced.apk twitch_revanced_signed.apk
if errorlevel 1 goto :error

popd
exit /b 0

:sign
set "PASSWORD="
set /p "PASSWORD="<"revanced-self-build.password.txt"
java -jar "apksigner.jar" sign ^
    --ks "revanced-self-build.keystore" ^
    --ks-pass "pass:!PASSWORD!" ^
    --out "%~2" ^
    "%~1"
exit /b %errorlevel%

:error
set "EXIT_CODE=%errorlevel%"
popd
exit /b %EXIT_CODE%
