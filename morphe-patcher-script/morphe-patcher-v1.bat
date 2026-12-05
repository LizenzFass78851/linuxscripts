@echo off
setlocal

rem Run this file from its own directory, regardless of the current directory.
pushd "%~dp0"

set "FORCEMARK="
if /I "%~1"=="f" set "FORCEMARK=--force"

set "PATCHER_JAR="
for %%F in (morphe-desktop*.jar) do if exist "%%~fF" if not defined PATCHER_JAR set "PATCHER_JAR=%%~nxF"
if not defined PATCHER_JAR for %%F in (morphe-cli*.jar) do if exist "%%~fF" if not defined PATCHER_JAR set "PATCHER_JAR=%%~nxF"

set "PATCH_FILE="
for %%F in (patches-*.mpp) do if exist "%%~fF" if not defined PATCH_FILE set "PATCH_FILE=%%~nxF"

set "YOUTUBE_APK="
for %%F in (com.google.android.youtube*.apk) do if exist "%%~fF" if not defined YOUTUBE_APK set "YOUTUBE_APK=%%~nxF"

if not defined PATCHER_JAR (
    echo ERROR: No morphe-desktop*.jar or morphe-cli*.jar found.
    popd
    exit /b 1
)
if not defined PATCH_FILE (
    echo ERROR: No patches-*.mpp found.
    popd
    exit /b 1
)
if not defined YOUTUBE_APK (
    echo ERROR: No com.google.android.youtube*.apk found.
    popd
    exit /b 1
)

echo patch %YOUTUBE_APK%
java -jar "%PATCHER_JAR%" patch ^
    --patches "%PATCH_FILE%" ^
    %FORCEMARK% ^
    --disable "Swipe controls" ^
    --disable "Hide autoplay button" ^
    --disable "Always repeat" ^
    --disable "Downloads" ^
    --disable "Alternative thumbnails" ^
    --enable "Custom branding" ^
    --enable "Custom branding for YouTube" ^
    --options=appIcon=afn_blue ^
    --enable "Custom branding icon for YouTube" ^
    --options=appIcon=afn_blue ^
    --enable "Custom branding name for YouTube" ^
    --out "youtube_morphe.apk" ^
    "%YOUTUBE_APK%"
if errorlevel 1 goto :error

echo sign %YOUTUBE_APK%
set "PASSWORD="
set /p "PASSWORD="<"morphe-self-build.password.txt"
java -jar "apksigner.jar" sign ^
    --ks "morphe-self-build.keystore" ^
    --ks-pass "pass:%PASSWORD%" ^
    --out "youtube_morphe_signed.apk" ^
    "youtube_morphe.apk"
if errorlevel 1 goto :error

popd
exit /b 0

:error
set "EXIT_CODE=%errorlevel%"
popd
exit /b %EXIT_CODE%
