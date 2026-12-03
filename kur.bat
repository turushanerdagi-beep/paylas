@echo off
chcp 65001 >nul
title PAYLAS
cd /d "%~dp0"
if exist "C:\AndroidStudioQuail\flutter_sdk\bin\flutter.bat" set "PATH=C:\AndroidStudioQuail\flutter_sdk\bin;%PATH%"
del bitti.txt 2>nul
call flutter pub get > paketler.txt 2>&1
call flutter analyze > analiz.txt 2>&1
call flutter build apk --release --target-platform android-arm64 > derle.txt 2>&1
set ADB=adb
for %%P in ("%LOCALAPPDATA%\Android\Sdk" "%ANDROID_HOME%" "%ANDROID_SDK_ROOT%" "C:\Android\Sdk" "C:\Android") do if exist "%%~P\platform-tools\adb.exe" set "ADB=%%~P\platform-tools\adb.exe"
echo %ADB% > yukle.txt
"%ADB%" -s R5CY20QYJ4R uninstall com.erdagi.paylas >nul 2>&1
"%ADB%" -s R5CY20QYJ4R install -r build\app\outputs\flutter-apk\app-release.apk >> yukle.txt 2>&1
findstr /C:"Success" yukle.txt >nul || ("%ADB%" -s R5CY20QYJ4R uninstall com.erdagimuhendislik.paylas >> yukle.txt 2>&1 & "%ADB%" -s R5CY20QYJ4R install build\app\outputs\flutter-apk\app-release.apk >> yukle.txt 2>&1)
"%ADB%" -s R5CY20QYJ4R shell am force-stop com.erdagimuhendislik.paylas >> yukle.txt 2>&1
"%ADB%" -s R5CY20QYJ4R shell monkey -p com.erdagimuhendislik.paylas -c android.intent.category.LAUNCHER 1 >> yukle.txt 2>&1
ping -n 9 127.0.0.1 >nul
"%ADB%" -s R5CY20QYJ4R exec-out screencap -p > ekran1.png
"%ADB%" -s R5CY20QYJ4R shell input swipe 500 1900 500 700 400
ping -n 4 127.0.0.1 >nul
"%ADB%" -s R5CY20QYJ4R exec-out screencap -p > ekran2.png
"%ADB%" -s R5CY20QYJ4R shell input swipe 500 1900 500 500 400
ping -n 4 127.0.0.1 >nul
"%ADB%" -s R5CY20QYJ4R exec-out screencap -p > ekran3.png
"%ADB%" -s R5CY20QYJ4R shell am force-stop com.erdagimuhendislik.paylas
"%ADB%" -s R5CY20QYJ4R shell monkey -p com.erdagimuhendislik.paylas -c android.intent.category.LAUNCHER 1 >nul 2>&1
ping -n 7 127.0.0.1 >nul
"%ADB%" -s R5CY20QYJ4R shell input tap 250 1290
ping -n 5 127.0.0.1 >nul
"%ADB%" -s R5CY20QYJ4R exec-out screencap -p > ekran4.png
"%ADB%" -s R5CY20QYJ4R shell input keyevent 4
echo bitti> bitti.txt
exit
