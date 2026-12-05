@echo off
setlocal EnableDelayedExpansion
pushd "%~dp0"

set "FORCEMARK="
if /I "%~1"=="f" set "FORCEMARK=--force"
set "CLI_JAR="
for %%F in (revanced-cli*.jar) do if exist "%%~fF" if not defined CLI_JAR set "CLI_JAR=%%~nxF"
set "PATCH_FILE="
for %%F in (patches-*.rvp) do if exist "%%~fF" if not defined PATCH_FILE set "PATCH_FILE=%%~nxF"
set "YOUTUBE_APK="
for %%F in (com.google.android.youtube*.apk) do if exist "%%~fF" if not defined YOUTUBE_APK set "YOUTUBE_APK=%%~nxF"
set "TWITCH_APK="
for %%F in (tv.twitch.android.app*.apk) do if exist "%%~fF" if not defined TWITCH_APK set "TWITCH_APK=%%~nxF"

java -jar "!CLI_JAR!" patch ^
    --patches "!PATCH_FILE!" ^
    !FORCEMARK! ^
    --disable "Swipe controls" ^
    --disable "Hide autoplay button" ^
    --disable "Always repeat" ^
    --disable "Downloads" ^
    --disable "Alternative thumbnails" ^
    --enable "Custom branding" ^
    --enable "Custom branding icon for YouTube" ^
    --options=appIcon=afn_blue ^
    --enable "Custom branding name for YouTube" ^
    --out youtube_revanced.apk ^
    "!YOUTUBE_APK!"
if errorlevel 1 goto :error
call :sign youtube_revanced.apk youtube_revanced_signed.apk
if errorlevel 1 goto :error

java -jar "!CLI_JAR!" patch ^
    --patches "!PATCH_FILE!" ^
    !FORCEMARK! ^
    --disable "Show deleted messages" ^
    --out twitch_revanced.apk ^
    "!TWITCH_APK!"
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
