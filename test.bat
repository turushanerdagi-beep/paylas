@echo off
cd /d "%~dp0"
set ADB=C:\Android\Sdk\platform-tools\adb.exe
set D=-s R5CY20QYJ4R
del t_bitti.txt 2>nul
for /f "usebackq delims=" %%L in ("test_komut.txt") do (
  if "%%L"=="BEKLE" ( ping -n 4 127.0.0.1 >nul ) else if "%%L"=="UZUNBEKLE" ( ping -n 31 127.0.0.1 >nul ) else if "%%L"=="CEK1" ( "%ADB%" %D% exec-out screencap -p > t1.png ) else if "%%L"=="CEK2" ( "%ADB%" %D% exec-out screencap -p > t2.png ) else if "%%L"=="CEK3" ( "%ADB%" %D% exec-out screencap -p > t3.png ) else if "%%L"=="LOG" ( "%ADB%" %D% logcat -d -b crash > t_log.txt ) else ( "%ADB%" %D% %%L )
)
echo bitti> t_bitti.txt
exit
