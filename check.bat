@echo off
echo Checking Flutter code...
cd flutter_application_1
flutter analyze --no-fatal-infos
echo.
echo Analysis complete. Press any key to exit.
pause >nul