@echo off
setlocal EnableDelayedExpansion
pushd "%~dp0"

set "FORCEMARK="
if /I "%~1"=="f" set "FORCEMARK=--force"
set "CLI_JAR="
for %%F in (revanced-cli*.jar) do if exist "%%~fF" if not defined CLI_JAR set "CLI_JAR=%%~nxF"
set "PATCH_FILE="
for %%F in (patches-*.rvp) do if exist "%%~fF" if not defined PATCH_FILE set "PATCH_FILE=%%~nxF"

for %%A in (com.google.android.youtube*.apk) do if exist "%%~fA" (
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
        --out "%%~nxA_youtube_revanced.apk" ^
        "%%~nxA"
    if errorlevel 1 goto :error
    call :sign "%%~nxA_youtube_revanced.apk" "%%~nxA_youtube_revanced_signed.apk"
    if errorlevel 1 goto :error
)

for %%A in (tv.twitch.android.app*.apk) do if exist "%%~fA" (
    java -jar "!CLI_JAR!" patch ^
        --patches "!PATCH_FILE!" ^
        !FORCEMARK! ^
        --disable "Show deleted messages" ^
        --out "%%~nxA_twitch_revanced.apk" ^
        "%%~nxA"
    if errorlevel 1 goto :error
    call :sign "%%~nxA_twitch_revanced.apk" "%%~nxA_twitch_revanced_signed.apk"
    if errorlevel 1 goto :error
)

popd
exit /b 0

:sign
set "PASSWORD="
set /p "PASSWORD="<"revanced-self-build.password.txt"
java -jar "apksigner.jar" sign --ks "revanced-self-build.keystore" --ks-pass "pass:!PASSWORD!" --out "%~2" "%~1"
exit /b %errorlevel%

:error
set "EXIT_CODE=%errorlevel%"
popd
exit /b %EXIT_CODE%
