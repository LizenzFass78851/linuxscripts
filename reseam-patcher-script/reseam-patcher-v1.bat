@echo off
setlocal EnableDelayedExpansion
pushd "%~dp0"

set "FORCEMARK="
if /I "%~1"=="f" set "FORCEMARK=--ignore-versions"
set "RVX_BUNDLE_TRUST=db2e5a51daef4effaae1e8bf487aa7483e56f706f2428f123174f0dea663241e"
set "RESEAM_BUNDLE_TRUST=556c1b22f4e03398212ba10fe6a31db252df49f599b938d24a9f2b6baec41a1d"
set "RESEAM_EXE="
for %%F in (reseam-windows-x64.exe reseam.exe reseam-windows-x64) do if exist "%%~fF" if not defined RESEAM_EXE set "RESEAM_EXE=%%~nxF"
set "PATCH_BUNDLE="
for %%F in (*rvx*patches.reseam) do if exist "%%~fF" if not defined PATCH_BUNDLE set "PATCH_BUNDLE=%%~nxF"
if not defined PATCH_BUNDLE (
    for %%F in (reseam-patches.reseam) do if exist "%%~fF" set "PATCH_BUNDLE=%%~nxF"
)
if not defined PATCH_BUNDLE (
    for %%F in (*patches.reseam) do if exist "%%~fF" set "PATCH_BUNDLE=%%~nxF"
)
set "YOUTUBE_APK="
for %%F in (com.google.android.youtube*.apk) do if exist "%%~fF" if not defined YOUTUBE_APK set "YOUTUBE_APK=%%~nxF"
set "PATCH_BUNDLE_KIND=original"
set "PATCH_TRUST_ARG="
if /I "%PATCH_BUNDLE:rvx=%" neq "%PATCH_BUNDLE%" (
    set "PATCH_BUNDLE_KIND=rvx"
    set "PATCH_TRUST_ARG=--trust %RVX_BUNDLE_TRUST%"
) else (
    set "PATCH_TRUST_ARG=--trust %RESEAM_BUNDLE_TRUST%"
)

if not defined RESEAM_EXE (
    echo ERROR: No Windows ReSeam executable found.
    popd
    exit /b 1
)
if not defined PATCH_BUNDLE (
    echo ERROR: No *patches.reseam bundle found.
    popd
    exit /b 1
)
if not defined YOUTUBE_APK (
    echo ERROR: No com.google.android.youtube*.apk found.
    popd
    exit /b 1
)

echo patch %YOUTUBE_APK%
if "%PATCH_BUNDLE_KIND%"=="rvx" (
    "%RESEAM_EXE%" patch ^
        --bundle "%PATCH_BUNDLE%" ^
        %PATCH_TRUST_ARG% ^
        %FORCEMARK% ^
        --leave-out-failed ^
        --disable "Swipe controls" ^
        --disable "Disable playlist autoplay" ^
        --disable "Downloads" ^
        --enable "Custom branding for YouTube" ^
        --option "rvx-patches/app.morphe.patches.youtube.layout.branding.customBrandingPatch.appIcon=afn_blue" ^
        --output "youtube_reseam.apk" ^
        "%YOUTUBE_APK%"
) else (
    "%RESEAM_EXE%" patch ^
        --bundle "%PATCH_BUNDLE%" ^
        %PATCH_TRUST_ARG% ^
        %FORCEMARK% ^
        --leave-out-failed ^
        --disable "Swipe controls" ^
        --disable "Alternative thumbnails" ^
        --disable "Downloads" ^
        --output "youtube_reseam.apk" ^
        "%YOUTUBE_APK%"
)
if errorlevel 1 goto :error

echo sign %YOUTUBE_APK%
set "PASSWORD="
set /p "PASSWORD="<"reseam-self-build.password.txt"
java -jar "apksigner.jar" sign ^
    --ks "reseam-self-build.keystore" ^
    --ks-pass "pass:%PASSWORD%" ^
    --out "youtube_reseam_signed.apk" ^
    "youtube_reseam.apk"
if errorlevel 1 goto :error

popd
exit /b 0

:error
set "EXIT_CODE=%errorlevel%"
popd
exit /b %EXIT_CODE%
