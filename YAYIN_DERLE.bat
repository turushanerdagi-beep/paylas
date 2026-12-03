@echo off
chcp 65001 >nul
title PAYLAS - Magaza paketi
cd /d "%~dp0"
if exist "C:\AndroidStudioQuail\flutter_sdk\bin\flutter.bat" set "PATH=C:\AndroidStudioQuail\flutter_sdk\bin;%PATH%"
rem Yukleme imzasi: diger uygulamalarla ayni key.properties (sifreleri Claude gormez, yalniz dosya kopyalanir).
if not exist android\key.properties if exist ..\dinle_ogren_anla\android\key.properties copy /y ..\dinle_ogren_anla\android\key.properties android\key.properties >nul
if not exist android\key.properties (
  echo IMZA_YOK > yayin_derle_sonuc.txt
  goto son
)
call flutter build appbundle --release --dart-define=REKLAM_CANLI=1 > yayin_derle_sonuc.txt 2>&1
if errorlevel 1 goto hata
if not exist yayin mkdir yayin
copy /y build\app\outputs\bundle\release\app-release.aab "yayin\Paylas_1.0.0+1.aab" >nul
if errorlevel 1 goto hata
echo YAYIN_HAZIR >> yayin_derle_sonuc.txt
goto son
:hata
echo HATA >> yayin_derle_sonuc.txt
:son
echo BITTI >> yayin_derle_sonuc.txt
exit
