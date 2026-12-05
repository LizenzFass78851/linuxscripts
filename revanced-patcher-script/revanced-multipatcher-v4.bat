@echo off
setlocal EnableDelayedExpansion
pushd "%~dp0"

set "FORCEMARK="
if /I "%~1"=="f" set "FORCEMARK=--force"
set "CLI_JAR="
for %%F in (revanced-cli*.jar) do if exist "%%~fF" if not defined CLI_JAR set "CLI_JAR=%%~nxF"
set "PATCH_BUNDLE="
for %%F in (revanced-patches*.jar) do if exist "%%~fF" if not defined PATCH_BUNDLE set "PATCH_BUNDLE=%%~nxF"
set "INTEGRATIONS="
for %%F in (revanced-integrations*.apk) do if exist "%%~fF" if not defined INTEGRATIONS set "INTEGRATIONS=%%~nxF"

for %%A in (com.google.android.youtube*.apk) do if exist "%%~fA" (
    java -jar "!CLI_JAR!" patch ^
        --patch-bundle "!PATCH_BUNDLE!" ^
        !FORCEMARK! ^
        --exclude "Swipe controls" ^
        --exclude "Hide autoplay button" ^
        --exclude "Always autorepeat" ^
        --exclude "Downloads" ^
        --exclude "Alternative thumbnails" ^
        --out "%%~nxA_youtube_revanced.apk" ^
        --merge "!INTEGRATIONS!" ^
        "%%~nxA"
    if errorlevel 1 goto :error
    call :sign "%%~nxA_youtube_revanced.apk" "%%~nxA_youtube_revanced_signed.apk"
    if errorlevel 1 goto :error
)

for %%A in (tv.twitch.android.app*.apk) do if exist "%%~fA" (
    java -jar "!CLI_JAR!" patch ^
        --patch-bundle "!PATCH_BUNDLE!" ^
        !FORCEMARK! ^
        --exclude "Show deleted messages" ^
        --out "%%~nxA_twitch_revanced.apk" ^
        --merge "!INTEGRATIONS!" ^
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
