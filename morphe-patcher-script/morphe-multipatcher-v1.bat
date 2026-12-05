@echo off
setlocal EnableDelayedExpansion

rem Run this file from its own directory, regardless of the current directory.
pushd "%~dp0"

set "FORCEMARK="
if /I "%~1"=="f" set "FORCEMARK=--force"

set "PATCHER_JAR="
for %%F in (morphe-desktop*.jar) do if exist "%%~fF" if not defined PATCHER_JAR set "PATCHER_JAR=%%~nxF"
if not defined PATCHER_JAR for %%F in (morphe-cli*.jar) do if exist "%%~fF" if not defined PATCHER_JAR set "PATCHER_JAR=%%~nxF"

set "PATCH_FILE="
for %%F in (patches-*.mpp) do if exist "%%~fF" if not defined PATCH_FILE set "PATCH_FILE=%%~nxF"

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

for %%A in (com.google.android.youtube*.apk) do if exist "%%~fA" (
    echo patch %%~nxA
    java -jar "!PATCHER_JAR!" patch ^
        --patches "!PATCH_FILE!" ^
        !FORCEMARK! ^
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
        --out "%%~nxA_youtube_morphe.apk" ^
        "%%~nxA"
    if errorlevel 1 goto :error

    echo sign %%~nxA
    set "PASSWORD="
    set /p "PASSWORD="<"morphe-self-build.password.txt"
    java -jar "apksigner.jar" sign ^
        --ks "morphe-self-build.keystore" ^
        --ks-pass "pass:!PASSWORD!" ^
        --out "%%~nxA_youtube_morphe_signed.apk" ^
        "%%~nxA_youtube_morphe.apk"
    if errorlevel 1 goto :error
)

popd
exit /b 0

:error
set "EXIT_CODE=%errorlevel%"
popd
exit /b %EXIT_CODE%
