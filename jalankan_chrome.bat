@echo off
setlocal
cd /d "%~dp0"
call flutter pub get
if errorlevel 1 goto gagal
if not exist web\sqlite3.wasm goto setup
if not exist web\sqflite_sw.js goto setup
goto mulai
:setup
call dart run sqflite_common_ffi_web:setup
if errorlevel 1 goto gagal
if not exist web\sqlite3.wasm goto gagal
if not exist web\sqflite_sw.js goto gagal
:mulai
call flutter run -d chrome --web-port=8080
if errorlevel 1 goto gagal
exit /b 0
:gagal
echo Periksa pesan di atas. Setup pertama memerlukan internet, Flutter, Dart, dan Chrome.
pause
exit /b 1
