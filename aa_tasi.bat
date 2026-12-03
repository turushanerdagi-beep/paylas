@echo off
cd /d "%~dp0"
move /Y "%USERPROFILE%\Downloads\paylas_arka_*.png" "%~dp0arka\" > tasi_sonuc.txt 2>&1
echo bitti>> tasi_sonuc.txt
exit
